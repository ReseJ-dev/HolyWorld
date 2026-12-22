HwWorld game;
I64 zoomHw=8,cxHw=64,cyHw=64,speedHw=1,pauseHw=1,toolHw=0,selHw=2;
U8 *eventHw[10]={"","Ford opened","Ford closed","Rain upstream","Grain loaded","Route blocked","Moving again","Grain delivered","Wood delivered","Harvest"};
U0 BoxHw(CDC *dc,I64 x,I64 y,I64 a,I64 b,I64 c) {
  dc->color=c; GrRect(dc,x,y,a,b);
}
I64 XHw(I64 p) {return 256+(p%128-cxHw)*zoomHw;}
I64 YHw(I64 p) {return 216+(p/128-cyHw)*zoomHw;}
U0 DrawHw(CTask *task,CDC *dc) {
  I64 x,y,p,i,j,k,c,z=zoomHw,u,v;
  HwWorld *w=&game;
  BoxHw(dc,0,0,640,480,0);
  for(y=0;y<384;y+=z)
    for(x=0;x<512;x+=z) {
      u=cxHw+(x-256)/z; v=cyHw+(y-192)/z;
      if (u>=0 && u<128 && v>=0 && v<128) {
        p=v*128+u; k=w->terrain[p];
        c=2;
        if (k==1) c=1;
        if (k==3) {c=6; if (HwBlocked(w)) c=9;}
        BoxHw(dc,x,y+24,z,z,c);
        if (k==2) {
          BoxHw(dc,x+z/2,y+24,2,z,6);
          BoxHw(dc,x,y+23,z-1,z/2+1,0);
          BoxHw(dc,x+1,y+22,z-2,z/2,10);
        }
        if (k==1 && (p+w->tick/4)%5==0) BoxHw(dc,x,y+26,z/2,1,11);
        if (!k && p%7==0) BoxHw(dc,x+1,y+26,2,1,10);
      }
    }
  for(i=0;i<2;i++) {
    x=XHw(w->camp[i]); y=YHw(w->camp[i]);
    if (x>30 && x<480 && y>65 && y<365) {
      c=6; if (w->crop[i]>=3) c=14;
      BoxHw(dc,x-24,y-36,48,20,6);
      for(j=0;j<6;j++) BoxHw(dc,x-22+j*8,y-35,4,18,c);
      BoxHw(dc,x-12,y-10,24,16,15);
      BoxHw(dc,x-4,y-4,6,10,6);
      for(j=0;j<8;j++) BoxHw(dc,x-14+j,y-10-j,28-2*j,1,12-3*i);
      for(j=0;j<MinI64(10,w->grain[i]/4);j++)
        BoxHw(dc,x-20+j*4,y+11,3,5,14);
      dc->color=15;
      GrPrint(dc,x-24,y+22,"G%d W%d",w->grain[i],w->wood[i]);
    }
  }
  x=XHw(w->pos); y=YHw(w->pos);
  if (w->cart && x>=0 && x<492 && y>30 && y<390) {
    BoxHw(dc,x,y,15,8,6);
    if (w->load) BoxHw(dc,x+1,y-4,12,6,14);
    if (w->logs) BoxHw(dc,x+1,y-4,12,6,7);
    BoxHw(dc,x+1,y+7,4,4,0); BoxHw(dc,x+10,y+7,4,4,0);
  }
  BoxHw(dc,0,0,640,24,1); BoxHw(dc,512,24,128,384,8);
  dc->color=15;
  GrPrint(dc,8,8,"HOLYWORLD   DAY %d    TICK %d    %dx",w->tick/12+1,w->tick,speedHw);
  if (pauseHw) GrPrint(dc,420,8,"PAUSED");
  GrPrint(dc,520,40,"RIVER VALLEY");
  GrPrint(dc,520,64,"West  %d G",w->grain[0]);
  GrPrint(dc,520,80,"East  %d G",w->grain[1]);
  GrPrint(dc,520,112,"Ford %d / 2",w->depth);
  GrPrint(dc,520,128,"Lag 4 ticks");
  if (HwBlocked(w)) GrPrint(dc,520,144,"CLOSED");
  else GrPrint(dc,520,144,"OPEN");
  if (selHw<2) {
    GrPrint(dc,520,176,"Camp %d",selHw+1);
    GrPrint(dc,520,192,"Wood %d",w->wood[selHw]);
    GrPrint(dc,520,208,"Keep %d",w->reserve[selHw]);
  } else {
    GrPrint(dc,520,176,"Cart 01");
    GrPrint(dc,520,192,"Grain %d",w->load);
    GrPrint(dc,520,208,"Wood %d",w->logs);
    if (w->waiting) GrPrint(dc,520,224,"Wait: ford");
    else if (w->leg==1) GrPrint(dc,520,224,"To East");
    else if (w->leg==2) GrPrint(dc,520,224,"To West");
  }
  GrPrint(dc,520,256,"R Rain");
  GrPrint(dc,520,272,"B Barrier");
  GrPrint(dc,520,288,"O Open +60");
  GrPrint(dc,520,304,"S Save L Load");
  GrPrint(dc,520,320,"N New");
  GrPrint(dc,520,336,"D Rain demo");
  GrPrint(dc,520,352,"E Edit");
  GrPrint(dc,520,368,"Q Quit");
  if (toolHw==1) GrPrint(dc,8,416,"Rain upstream: 36 ticks. Enter to apply, Esc to cancel");
  else if (toolHw==2) GrPrint(dc,8,416,"EDIT: click west/east bank to place camp. B toggles ford. E ends.");
  else GrPrint(dc,8,416,"SPACE Pause   . Step   1/2/3 Speed   Arrows Move   +/- Zoom");
  for(i=0;i<3 && i<w->events;i++) {
    j=(w->events-1-i)%64;
    GrPrint(dc,8,432+14*i,"T%d  %s  [%d,%d]",w->when[j],eventHw[w->what[j]],w->where[j]%128,w->where[j]/128);
  }
}
U0 HwPlay() {
  I64 ch,sc,msg,i,p,x,y;
  F64 next=tS;
  HwInit(&game);
  SettingsPush; AutoComplete; WinBorder; WinMax; DocCursor; DocClear;
  Fs->draw_it=&DrawHw;
  while (TRUE) {
    msg=ScanMsg(&ch,&sc,1<<MSG_KEY_DOWN|1<<MSG_MS_L_DOWN);
    if (msg==MSG_MS_L_DOWN && ch<512 && sc>=24 && sc<408) {
      x=cxHw+ch/zoomHw-256/zoomHw;
      y=cyHw+(sc-24)/zoomHw-192/zoomHw;
      p=y*128+x;
      if (x>=0 && x<128 && y>=0 && y<128 && toolHw==2 && !game.tick &&
          HwPass(&game,p) && Abs(x-64)>2) {
        game.camp[x>64]=p; game.pos=game.camp[0];
      } else {
        selHw=2;
        for(i=0;i<2;i++)
          if (Abs(ch-XHw(game.camp[i]))<16 && Abs(sc-YHw(game.camp[i]))<18) selHw=i;
      }
    }
    if (msg==MSG_KEY_DOWN) {
      sc&=255;
      if (ch=='q') break;
      if (ch==CH_ESC) toolHw=0;
      if (ch=='n' || ch=='d') {
        HwInit(&game); toolHw=0; pauseHw=1;
        if (ch=='d') {HwQueue(&game,54,HW_RAIN); pauseHw=0;}
      }
      if (ch=='e' && !game.tick) {pauseHw=1; toolHw=2-toolHw;}
      if (ch==' ' && !toolHw) pauseHw=!pauseHw;
      if (ch=='.' && pauseHw && !toolHw) HwStep(&game);
      if (ch=='1') speedHw=1;
      if (ch=='2') speedHw=4;
      if (ch=='3') speedHw=8;
      if (ch=='r') toolHw=1;
      if (ch==CH_SHIFT_ESC) toolHw=0;
      if (ch=='\n' && toolHw==1) {HwQueue(&game,game.tick+1,HW_RAIN); toolHw=0;}
      if (ch=='b') {
        if (toolHw==2) game.closed=!game.closed;
        else HwQueue(&game,game.tick+1,HW_CLOSE-game.closed);
      }
      if (ch=='o') HwQueue(&game,game.tick+60,HW_OPEN);
      if (ch=='s') HwSlotIO(&game,TRUE);
      if (ch=='l') {pauseHw=1; toolHw=0; HwSlotIO(&game,FALSE);}
      if (ch=='+' || ch=='=') zoomHw=MinI64(16,zoomHw*2);
      if (ch=='-') zoomHw=MaxI64(4,zoomHw/2);
      if (sc==SC_CURSOR_LEFT) cxHw=MaxI64(0,cxHw-2);
      if (sc==SC_CURSOR_RIGHT) cxHw=MinI64(127,cxHw+2);
      if (sc==SC_CURSOR_UP) cyHw=MaxI64(0,cyHw-2);
      if (sc==SC_CURSOR_DOWN) cyHw=MinI64(127,cyHw+2);
    }
    if (tS>=next) {
      if (!pauseHw) HwStep(&game);
      next=tS+0.125/speedHw;
    }
    Sleep(5);
  }
  Fs->draw_it=NULL; SettingsPop;
  ExitAiwnios;
}
