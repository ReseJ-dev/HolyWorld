HwWorld game;
HwWorld draft;
HwWorld originHw,playbackHw;
I64 stopHw=-1;
U64 expectedHw;
I64 brushHw=0,campHw=0,cmdHw=-1;
U8 *brushName[4]={"Camp","Water","Land","Fertile"};
U8 *noticeHw="";
I64 zoomHw=8,cxHw=64,cyHw=64,speedHw=1,pauseHw=1,toolHw=0,selHw=2;
I64 followHw=-1,offsetHw=0,historyHw=0;
U8 *optionsHw[6]={"Off","Open ford","Close ford","Rain","West blight","East blight"};
U8 *eventHw[18]={"","Ford opened","Ford closed","Rain upstream","Grain loaded","Route blocked","Moving again","Grain delivered","Wood delivered","Harvest","New household","Migrated","Founded village","Built city","Forest depleted","Poor season","Crop blight","Forest returns"};
// Logical UI units preserve the original layout. Draw directly into the
// native screen DC, including one-device-pixel details and font contours.
#define HW_SCALE (GR_WIDTH/640)
CDC *hwGlyph[128];

U0 InitGlyphsHw() {
  I64 ch,x,y,i,j,a,b,c,d,e;
  U64 bits;
  CDC *g;
  if (HW_SCALE==1) return;
  for(ch=33;ch<127;ch++) {
    g=DCNew(16,16);
    hwGlyph[ch]=g;
    MemSet(g->body,TRANSPARENT,16*16);
    bits=text.font[ch];
    for(y=0;y<8;y++) for(x=0;x<8;x++) {
      i=y*8+x;
      e=Bt(&bits,i);
      a=y>0 && Bt(&bits,i-8);
      b=x>0 && Bt(&bits,i-1);
      c=x<7 && Bt(&bits,i+1);
      d=y<7 && Bt(&bits,i+8);
      j=y*32+x*2;
      if (e) {
        g->body[j]=g->body[j+1]=WHITE;
        g->body[j+16]=g->body[j+17]=WHITE;
      }
      // Preserve thin stems, fill diagonal joins at native resolution.
      if (e && a!=d && b!=c) {
        if (!a && !b) g->body[j]=TRANSPARENT;
        if (!a && !c) g->body[j+1]=TRANSPARENT;
        if (!d && !b) g->body[j+16]=TRANSPARENT;
        if (!d && !c) g->body[j+17]=TRANSPARENT;
      }
      if (!e && a!=d && b!=c) {
        if (a && b) g->body[j]=WHITE;
        if (a && c) g->body[j+1]=WHITE;
        if (d && b) g->body[j+16]=WHITE;
        if (d && c) g->body[j+17]=WHITE;
      }
    }
  }
}
U0 LabelHw(CDC *dc,I64 x,I64 y,U8 *fmt,...) {
  U8 *buf=StrPrintJoin(NULL,fmt,argc,argv),*s=buf;
  I64 ch;
  if (HW_SCALE==1) GrPutS(dc,x,y,buf);
  else {
    x*=HW_SCALE; y*=HW_SCALE;
    while (ch=*s++) {
      if (ch>32 && ch<127) GrBlot(dc,x,y,hwGlyph[ch]);
      x+=15;
    }
  }
  Free(buf);
}
U0 BoxHw(CDC *dc,I64 x,I64 y,I64 a,I64 b,I64 c) {
  dc->color=c; GrRect(dc,x*HW_SCALE,y*HW_SCALE,a*HW_SCALE,b*HW_SCALE);
}
I64 XHw(I64 p) {return 256+(p%128-cxHw)*zoomHw;}
I64 YHw(I64 p) {return 216+(p/128-cyHw)*zoomHw;}
#include "T:/Civ/src/Landscape.HC"
#include "T:/Civ/src/Village.HC"
#include "T:/Civ/src/Hud.HC"
U0 InitViewHw() {
  InitGlyphsHw;
  if (HW_SCALE==2) InitLandscapeHw;
}
U0 DrawHw(CTask *task,CDC *dc) {
  I64 x,y,p,i,j,k,c,z=zoomHw,u,v;
  HwWorld *w=&game;
  if (!task) return;
  if (toolHw==2) w=&draft;
  if (HW_SCALE==2) {
    LandscapeHw(dc,w,z);
    for(i=0;i<w->towns;i++) VillageHw(dc,w,i,z);
    WagonHw(dc,w);
    if (w->wet || toolHw==1) RainHw(dc,w);
    BoxHw(dc,0,408,640,72,0);
  }
  else {
    BoxHw(dc,0,0,640,480,0);
    for(y=0;y<384;y+=z)
      for(x=0;x<512;x+=z) {
        u=cxHw+(x-256)/z; v=cyHw+(y-192)/z;
        if (u>=0 && u<128 && v>=0 && v<128) {
          p=v*128+u; k=w->terrain[p];
          c=2;
          if (k==1) {
            c=1;
            if (u>0 && u<127 && (w->terrain[p-1]!=1 || w->terrain[p+1]!=1)) c=9;
          }
          if (k==4) c=10;
          if (k==3) {c=6; if (HwBlocked(w)) c=9;}
          BoxHw(dc,x,y+24,z,z,c);
          if (!k && v==64 && w->camp[0]/128==64 && w->camp[1]/128==64 &&
              p>w->camp[0] && p<w->camp[1]) {
            BoxHw(dc,x,y+25,z,z-2,6);
            BoxHw(dc,x+1,y+26,2,1,7);
          }
          if (k==3 && !HwBlocked(w)) {
            BoxHw(dc,x,y+25,z,1,14);
            BoxHw(dc,x,y+23+z,z,1,14);
          }
          if (k==2) {
            BoxHw(dc,x+z/2,y+24,2,z,6);
            BoxHw(dc,x,y+24,z-1,z/2+1,0);
            BoxHw(dc,x+1,y+23,z-2,z/2,10);
            BoxHw(dc,x+z/2-1,y+21,2,3,10);
          }
          if (k==1 && (p+w->tick/4)%5==0) BoxHw(dc,x,y+26,z/2,1,11);
          if (!k && p%7==0) BoxHw(dc,x+1,y+26,2,1,10);
        }
      }
    for(i=0;i<w->towns;i++) {
      x=XHw(w->camp[i]); y=YHw(w->camp[i]);
      if (x>30 && x<480 && y>65 && y<365) {
        c=0; if (w->crop[i]) c=10;
        if (w->crop[i]>=3) c=14;
        BoxHw(dc,x-26,y-40,52,22,0);
        BoxHw(dc,x-25,y-39,50,20,6);
        for(j=0;j<8;j++) BoxHw(dc,x-23+j*6,y-38,3,18,c);
        BoxHw(dc,x-13,y-10,27,18,0);
        BoxHw(dc,x-12,y-10,24,16,15);
        BoxHw(dc,x-4,y-4,6,10,6);
        BoxHw(dc,x+5,y-6,4,5,1);
        BoxHw(dc,x-10,y-6,4,5,1);
        for(j=0;j<8;j++) BoxHw(dc,x-14+j,y-10-j,28-2*j,1,12-3*(i%2));
        for(j=0;j<MinI64(4,w->families[i]);j++) {
          u=x-21+j*6; v=y-4-Abs((w->tick+j*5)%24-12);
          BoxHw(dc,u,v,3,3,15);
          BoxHw(dc,u-1,v+3,5,4,12-3*(i%2));
          BoxHw(dc,u+(w->tick%2),v+7,2,2,0);
        }
        for(j=0;j<MinI64(10,w->grain[i]/4);j++)
          BoxHw(dc,x-20+j*4,y+11,3,5,14);
        BoxHw(dc,x-30,y+20,66,12,0);
        dc->color=15;
        LabelHw(dc,x-28,y+22,"G%d W%d",w->grain[i],w->wood[i]);
      }
    }
    x=XHw(w->pos); y=YHw(w->pos);
    if (w->cart && x>=0 && x<492 && y>30 && y<390) {
      BoxHw(dc,x,y,15,8,6);
      if (w->load) BoxHw(dc,x+1,y-4,12,6,14);
      if (w->logs) BoxHw(dc,x+1,y-4,12,6,7);
      BoxHw(dc,x+1,y+7,4,4,0); BoxHw(dc,x+10,y+7,4,4,0);
    }
    if (w->wet || toolHw==1) {
      for(i=0;i<80;i++) {
        x=XHw(HW_FORD)-64+(i*53)%128;
        y=32+(i*37+w->tick*5)%108;
        if (x>=0 && x<510) {
          dc->color=11;
          GrLine(dc,x*HW_SCALE,y*HW_SCALE,x*HW_SCALE+1,(y+4)*HW_SCALE-1);
        }
      }
    }
  }
  BoxHw(dc,0,0,640,24,1); BoxHw(dc,512,24,128,384,8);
  if (HW_SCALE==2) {
    HeaderHw(dc);
    if (toolHw!=2) ControlsHw(dc,w);
    FooterHw(dc,w);
  }
  dc->color=15;
  LabelHw(dc,88+32*(HW_SCALE-1),8,"YEAR %d  S%d  DAY %d   TICK %d   %dx",w->tick/1440+1,w->tick/360%4+1,w->tick/12%30+1,w->tick,speedHw);
  if (pauseHw) LabelHw(dc,420,8,"PAUSED");
  LabelHw(dc,520,40,"RIVER VALLEY");
  LabelHw(dc,520,64,"West  %d G",w->grain[0]);
  LabelHw(dc,520,80,"East  %d G",w->grain[1]);
  LabelHw(dc,520,112,"Ford %d / 2",w->depth);
  LabelHw(dc,520,128,"Lag 4 ticks");
  if (HwBlocked(w)) LabelHw(dc,520,144,"CLOSED");
  else LabelHw(dc,520,144,"OPEN");
  if (selHw>=4 && selHw-4<w->towns) {
    i=selHw-4;
    if (w->city[i]) LabelHw(dc,520,176,"City %d",i+1);
    else LabelHw(dc,520,176,"Village %d",i+1);
    LabelHw(dc,520,192,"Homes %d",w->families[i]);
    LabelHw(dc,520,208,"Wood %d",w->wood[i]);
    LabelHw(dc,520,224,"Grain %d",w->grain[i]);
  } else if (selHw<2) {
    LabelHw(dc,520,176,"Camp %d",selHw+1);
    LabelHw(dc,520,192,"Wood %d",w->wood[selHw]);
    LabelHw(dc,520,208,"Keep %d",w->reserve[selHw]);
  } else if (selHw==3) {
    LabelHw(dc,520,176,"River ford");
    LabelHw(dc,520,192,"Barrier %d",w->closed);
  } else {
    LabelHw(dc,520,176,"Cart 01");
    LabelHw(dc,520,192,"Grain %d",w->load);
    LabelHw(dc,520,208,"Wood %d",w->logs);
    if (w->waiting && w->depth>2) LabelHw(dc,520,224,"Wait: flood");
    else if (w->waiting) LabelHw(dc,520,224,"Wait: blocked");
    else if (w->leg==1) LabelHw(dc,520,224,"To East");
    else if (w->leg==2) LabelHw(dc,520,224,"To West");
  }
  LabelHw(dc,520,256,"R Rain");
  LabelHw(dc,520,272,"B Barrier");
  LabelHw(dc,520,288,"O Open +60");
  LabelHw(dc,520,304,"S Save L Load");
  LabelHw(dc,520,320,"N New");
  LabelHw(dc,520,336,"D Rain demo");
  LabelHw(dc,520,352,"E Edit");
  LabelHw(dc,520,368,"Q Quit");
  LabelHw(dc,520,384,"V Replay");
  if (toolHw==2) {
    BoxHw(dc,512,24,128,384,1);
    if (HW_SCALE==2) EditorChromeHw(dc);
    dc->color=15;
    LabelHw(dc,520,36,"EDIT  CAMP %d",campHw+1);
    LabelHw(dc,520,54,"Tab Switch");
    LabelHw(dc,520,72,"C %s",brushName[brushHw]);
    LabelHw(dc,520,90,"G Grain %d",w->grain[campHw]);
    LabelHw(dc,520,108,"W Wood %d",w->wood[campHw]);
    LabelHw(dc,520,126,"F Homes %d",w->families[campHw]);
    LabelHw(dc,520,144,"P Keep %d",w->reserve[campHw]);
    if (w->closed) LabelHw(dc,520,170,"B Closed");
    else LabelHw(dc,520,170,"B Open");
    LabelHw(dc,520,190,"O Open +60");
    LabelHw(dc,520,208,"K Close +60");
    LabelHw(dc,520,226,"R Rain +60");
    LabelHw(dc,520,250,"T Next event");
    LabelHw(dc,520,268,"[ -     ] +");
    LabelHw(dc,520,286,"X Cancel");
    LabelHw(dc,520,312,"S Save start");
    LabelHw(dc,520,330,"L Load start");
    LabelHw(dc,520,354,"E Apply");
    LabelHw(dc,520,372,"Esc Discard");
    LabelHw(dc,8,466,"Oracle 1 Open %d 2 Close %d 3 Rain %d 4 West blight %d 5 East blight %d",
      w->choices&1,(w->choices>>1)&1,(w->choices>>2)&1,(w->choices>>3)&1,(w->choices>>4)&1);
    LabelHw(dc,8,414,"Click: %s   Shift + G/W/F to reduce   %s",brushName[brushHw],noticeHw);
    if (cmdHw>=0) LabelHw(dc,8,434,"Selected #%d   T%d   %s",cmdHw,w->due[cmdHw],eventHw[w->kind[cmdHw]]);
    j=HwPending(w);
    if (j>=0) LabelHw(dc,8,452,"First pending: T%d   %s",w->due[j],eventHw[w->kind[j]]);
    return;
  }
  if (followHw>=0 && followHw<w->houses)
    LabelHw(dc,520,96,"F%d Y%d",followHw+1,w->born[followHw]);
  if (historyHw) {
    LabelHw(dc,8,416,"H Back  [ ] Page  Click place or family  F Next  Esc Stop  F%d",followHw+1);
    for(i=0;i<3 && i+offsetHw<MinI64(w->stories,HW_HISTORY);i++) {
      j=(w->stories-1-i-offsetHw)%HW_HISTORY;
      LabelHw(dc,8,430+12*i,"Y%d T%d  %s  [%d,%d]",w->date[j]/1440,w->date[j],eventHw[w->story[j]],w->site[j]%128,w->site[j]/128);
      if (w->who[j]>=0) LabelHw(dc,385,430+12*i,"Family %d from V%d",w->who[j]+1,w->source[j]+1);
    }
    return;
  }
  LabelHw(dc,8,468,"H History  F Follow %d   Villages+Cities %d  Homes %d  Oracle %s",followHw+1,w->towns,w->houses,optionsHw[w->oracle]);
  if (toolHw==1) LabelHw(dc,8,416,"Rain upstream: 36 ticks. Enter to apply, Esc to cancel");
  else LabelHw(dc,8,416,"SPACE Pause   . Step   1-5 Speed   Arrows Move   +/- Zoom");
  LabelHw(dc,520,416,"%s",noticeHw);
  for(i=0;i<3 && i<w->events;i++) {
    j=(w->events-1-i)%64;
    LabelHw(dc,8,430+12*i,"T%d  %s  [%d,%d]",w->when[j],eventHw[w->what[j]],w->where[j]%128,w->where[j]/128);
  }
}
U0 EditKeyHw(I64 ch) {
  I64 n=campHw,k=0;
  noticeHw="";
  if (ch==CH_ESC) {toolHw=0; return;}
  if (ch=='e') {
    if (draft.choices && draft.count>=64) {noticeHw="Queue full"; return;}
    MemCpy(&game,&draft,sizeof(HwWorld));
    MemCpy(&originHw,&game,sizeof(HwWorld));
    toolHw=0; noticeHw="Start ready"; return;
  }
  if (ch=='\t') campHw=1-n;
  if (ch=='c') brushHw=(brushHw+1)%4;
  if (ch=='g') draft.grain[n]+=2;
  if (ch=='G') draft.grain[n]=MaxI64(0,draft.grain[n]-2);
  if (ch=='w') draft.wood[n]+=2;
  if (ch=='W') draft.wood[n]=MaxI64(0,draft.wood[n]-2);
  if (ch>='1' && ch<='5') draft.choices^=1<<(ch-'1');
  if (ch=='f' && draft.families[n]<8) draft.families[n]++;
  if (ch=='F') draft.families[n]=MaxI64(1,draft.families[n]-1);
  if (ch=='p') draft.reserve[n]=16+(draft.reserve[n]-12)%12;
  if (ch=='b') draft.closed=!draft.closed;
  if (ch=='o') k=HW_OPEN;
  if (ch=='k') k=HW_CLOSE;
  if (ch=='r') k=HW_RAIN;
  if (k) {
    if (HwQueue(&draft,60,k)) cmdHw=draft.count-1;
    else noticeHw="Queue full";
  }
  if (ch=='t') {
    cmdHw=HwPending(&draft,cmdHw);
    if (cmdHw<0) cmdHw=HwPending(&draft);
  }
  if (cmdHw>=0) {
    if (ch=='[') HwChange(&draft,cmdHw,MaxI64(1,draft.due[cmdHw]-1));
    if (ch==']') HwChange(&draft,cmdHw,draft.due[cmdHw]+1);
    if (ch=='x') {HwChange(&draft,cmdHw,0); cmdHw=HwPending(&draft);}
  }
  if (ch=='s') {
    noticeHw="Save failed";
    if (HwScenario(&draft,TRUE)) noticeHw="Start saved";
  }
  if (ch=='l') {
    noticeHw="No start";
    if (HwScenario(&draft,FALSE)) {cmdHw=HwPending(&draft); noticeHw="Start loaded";}
  }
}
// Literal indexing can read a whole word in Aiwnios. Use a typed byte pointer.
I64 ButtonHw(U8 *keys,I64 i) {return keys[i];}
I64 PanelHw(I64 x,I64 sc) {
  if (toolHw==2) {
    if (sc>=48 && sc<156) return ButtonHw("\tcgwfp",(sc-48)/18);
    if (sc>=162 && sc<234) return ButtonHw("bokr",(sc-162)/18);
    if (sc>=260 && sc<278 && x<575) return '[';
    if (sc>=242 && sc<296) return ButtonHw("t]x",(sc-242)/18);
    if (sc>=304 && sc<340) return ButtonHw("sl",(sc-304)/18);
    if (sc>=346 && sc<364) return 'e';
    if (sc>=364 && sc<382) return CH_ESC;
  } else if (sc>=250 && sc<394) {
    if (sc>=298 && sc<314 && x>=575) return 'l';
    return ButtonHw("rbosndeqv",(sc-250)/16);
  }
  return 0;
}
I64 TileHw(I64 x,I64 y) {
  x=cxHw+x/zoomHw-256/zoomHw;
  y=cyHw+(y-24)/zoomHw-192/zoomHw;
  if (x<0 || x>=128 || y<0 || y>=128) return -1;
  return y*128+x;
}
U0 FocusHw(I64 p) {
  I64 i;
  cxHw=p%128; cyHw=p/128; selHw=2;
  if (game.terrain[p]==3) selHw=3;
  for(i=0;i<game.towns;i++) if (game.camp[i]==p) selHw=i+4;
}
U0 JumpHw(I64 row,Bool track=FALSE) {
  I64 j;
  if (row<0 || row>=3) return;
  if (historyHw) {
    if (offsetHw+row>=MinI64(game.stories,HW_HISTORY)) return;
    j=(game.stories-1-offsetHw-row)%HW_HISTORY;
    if (track && game.who[j]>=0) {
      followHw=game.who[j];
      FocusHw(game.camp[game.home[followHw]]);
      return;
    }
    FocusHw(game.site[j]);
  } else {
    if (row>=game.events) return;
    FocusHw(game.where[(game.events-1-row)%64]);
  }
  followHw=-1; pauseHw=1;
}
U0 AdvanceHw(I64 n) {
  if (!game.tick && stopHw<0 && game.choices && !game.oracle) {
    if (!HwOracle(&game)) {pauseHw=1; noticeHw="Queue full"; return;}
    MemCpy(&originHw,&game,sizeof(HwWorld));
  }
  if (stopHw>=0) n=MinI64(n,stopHw-game.tick);
  HwUntil(&game,game.tick+n);
  if (followHw>=0 && followHw<game.houses) FocusHw(game.camp[game.home[followHw]]);
}
U0 HwPlay() {
  I64 ch,sc,msg,i,p;
  F64 next=tS;
  HwInit(&game);
  MemCpy(&originHw,&game,sizeof(HwWorld));
  SettingsPush; AutoComplete; WinBorder; WinMax; DocCursor; DocClear;
  MenuPush("HolyWorld { }");
  InitViewHw;
  Fs->draw_it=&DrawHw;
  while (TRUE) {
    msg=ScanMsg(&ch,&sc,(1<<MSG_KEY_DOWN)|(1<<MSG_MS_L_DOWN));
    if (msg==MSG_MS_L_DOWN) {
      ch/=HW_SCALE; sc/=HW_SCALE;
    }
    if (msg==MSG_MS_L_DOWN && !toolHw && sc>=430 && sc<466) JumpHw((sc-430)/12,ch>=385);
    if (msg==MSG_MS_L_DOWN && ch>=512 && sc>=24 && sc<408) {
      ch=PanelHw(ch,sc);
      sc=0; msg=MSG_KEY_DOWN;
    }
    if (msg==MSG_MS_L_DOWN && ch<512 && sc>=24 && sc<408) {
      p=TileHw(ch,sc);
      if (toolHw==2) {
        noticeHw="Invalid tile";
        if (p>=0 && HwBrush(&draft,p,brushHw,campHw))
          noticeHw="Placed";
      } else if (toolHw==1) {
        if (HwQueue(&game,game.tick+1,HW_RAIN)) toolHw=0;
        else noticeHw="Queue full";
      } else {
        followHw=-1; selHw=2;
        if (p>=0 && game.terrain[p]==3) selHw=3;
        for(i=0;i<game.towns;i++)
          if (Abs(ch-XHw(game.camp[i]))<16 && Abs(sc-YHw(game.camp[i]))<18) selHw=i+4;
      }
    }
    if (msg==MSG_KEY_DOWN) {
      sc&=255;
      if (ch=='+' || ch=='=') zoomHw=MinI64(16,zoomHw*2);
      if (ch=='-') zoomHw=MaxI64(4,zoomHw/2);
      if (sc==SC_CURSOR_LEFT) cxHw=MaxI64(0,cxHw-2);
      if (sc==SC_CURSOR_RIGHT) cxHw=MinI64(127,cxHw+2);
      if (sc==SC_CURSOR_UP) cyHw=MaxI64(0,cyHw-2);
      if (sc==SC_CURSOR_DOWN) cyHw=MinI64(127,cyHw+2);
    }
    if (msg==MSG_KEY_DOWN && toolHw==2) EditKeyHw(ch);
    else if (msg==MSG_KEY_DOWN) {
      noticeHw="";
      sc&=255;
      if (ch=='h') {historyHw=!historyHw; offsetHw=0;}
      if (historyHw && ch=='[') offsetHw=MinI64(MaxI64(0,MinI64(game.stories,HW_HISTORY)-1),offsetHw+3);
      if (historyHw && ch==']') offsetHw=MaxI64(0,offsetHw-3);
      if (ch=='f' && game.houses) {
        followHw=(followHw+1)%game.houses;
        FocusHw(game.camp[game.home[followHw]]);
      }
      if (ch==CH_ESC || ch=='n' || ch=='d' || ch=='l' || ch=='v') {
        followHw=-1; historyHw=offsetHw=0;
      }
      if (ch=='q') break;
      if (ch==CH_ESC) toolHw=0;
      if (ch=='n' || ch=='d') {
        HwInit(&game); toolHw=0; pauseHw=1;
        if (ch=='d') {HwQueue(&game,54,HW_RAIN); pauseHw=0;}
        MemCpy(&originHw,&game,sizeof(HwWorld)); stopHw=-1;
      }
      if (ch=='v' && game.tick>originHw.tick && stopHw<0 &&
          HwReplayFrom(&originHw,&game,&playbackHw)) {
        stopHw=game.tick; expectedHw=HwCheck(&game);
        MemCpy(&game,&playbackHw,sizeof(HwWorld));
        pauseHw=0; toolHw=0; noticeHw="Replaying";
      }
      if (ch=='e' && !game.tick && stopHw<0) {
        pauseHw=1; MemCpy(&draft,&game,sizeof(HwWorld));
        cmdHw=HwPending(&draft); toolHw=2;
      }
      if (ch=='e' && game.tick) noticeHw="N then E";
      if (ch==' ' && !toolHw) pauseHw=!pauseHw;
      if (ch=='.' && pauseHw && !toolHw) AdvanceHw(1);
      if (ch=='1') speedHw=1;
      if (ch=='2') speedHw=4;
      if (ch=='3') speedHw=8;
      if (ch=='4') speedHw=120;
      if (ch=='5') speedHw=1440;
      if (ch=='r') toolHw=1;
      if (ch==CH_SHIFT_ESC) toolHw=0;
      if (ch=='\n' && toolHw==1) {HwQueue(&game,game.tick+1,HW_RAIN); toolHw=0;}
      if (ch=='b') HwQueue(&game,game.tick+1,HW_CLOSE-game.closed);
      if (ch=='o') HwQueue(&game,game.tick+60,HW_OPEN);
      if (ch=='s') {
        noticeHw="Save failed";
        if (HwSlotIO(&game,TRUE)) noticeHw="Saved";
      }
      if (ch=='l') {
        pauseHw=1; toolHw=0; noticeHw="No save";
        if (HwSlotIO(&game,FALSE)) {
          noticeHw="Loaded"; stopHw=-1;
          MemCpy(&originHw,&game,sizeof(HwWorld));
        }
      }

    }
    if (tS>=next) {
      if (!pauseHw) AdvanceHw(MaxI64(1,speedHw/8));
      next=tS+0.125/MinI64(8,speedHw);
    }
    if (stopHw>=0 && game.tick>=stopHw) {
      pauseHw=1; stopHw=-1; noticeHw="Replay differs";
      if (HwCheck(&game)==expectedHw) noticeHw="Replay OK";
    }
    Sleep(5);
  }
  Fs->draw_it=NULL; MenuPop; SettingsPop;
  ExitAiwnios;
}
