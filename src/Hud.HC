// HUD positions use the same logical rows as PanelHw. Icons and borders
// are native pixels. Keep the final display row for the system margin.
U0 BorderHw(CDC *d,I64 x,I64 y,I64 a,I64 b,I64 light,I64 dark) {
  FillHw(d,x,y,a,1,light); FillHw(d,x,y,1,b,light);
  FillHw(d,x,y+b-1,a,1,dark); FillHw(d,x+a-1,y,1,b,dark);
}
U0 BadgeHw(CDC *d,I64 x,I64 y,I64 c) {
  FillHw(d,x,y,18,14,0);
  FillHw(d,x+1,y+1,16,12,c);
  FillHw(d,x+3,y+3,12,2,15);
  FillHw(d,x+3,y+7,7,2,15);
  FillHw(d,x+16,y+1,1,12,8);
}
U0 IconHw(CDC *d,I64 x,I64 y,I64 id) {
  I64 i;
  if (id==0 || id==5) {
    FillHw(d,x+1,y+4,16,5,7); FillHw(d,x+4,y+1,9,6,15);
    FillHw(d,x+2,y+4,12,3,15);
    for(i=0;i<3;i++) LineHw(d,x+4+i*5,y+10,x+2+i*5,y+15,11);
  } else if (id==1) {
    FillHw(d,x+2,y+3,3,13,6); FillHw(d,x+13,y+3,3,13,6);
    FillHw(d,x,y+3,18,6,15);
    for(i=0;i<3;i++) FillHw(d,x+i*6,y+3,3,6,12);
  } else if (id==2) {
    d->color=15; GrCircle(d,x+8,y+8,7);
    LineHw(d,x+8,y+3,x+8,y+8,14); LineHw(d,x+8,y+8,x+12,y+10,14);
  } else if (id==3) {
    FillHw(d,x+1,y,15,16,1); FillHw(d,x+3,y,9,6,7);
    FillHw(d,x+8,y+1,2,4,0); FillHw(d,x+3,y+9,11,6,15);
    FillHw(d,x+4,y+11,8,1,8);
  } else if (id==4) {
    FillHw(d,x+6,y+1,4,15,10); FillHw(d,x+1,y+6,15,4,10);
  } else if (id==6) {
    for(i=0;i<4;i++) LineHw(d,x+1+i,y+12,x+12+i,y+1,14);
    FillHw(d,x+1,y+13,3,2,7);
  } else if (id==7) {
    FillHw(d,x+2,y+1,13,15,6); BorderHw(d,x+2,y+1,13,15,15,0);
    FillHw(d,x+10,y+8,2,2,14);
  } else {
    d->color=11; GrCircle(d,x+8,y+8,6);
    FillHw(d,x,y,8,8,8);
    for(i=0;i<5;i++) FillHw(d,x+2+i,y+4-i,1,i*2+1,11);
  }
}
U0 HeaderHw(CDC *d) {
  I64 i;
  FillHw(d,0,45,1280,2,9); FillHw(d,0,47,1280,1,0);
  // A small mountain and river crest.
  for(i=0;i<23;i++) {
    FillHw(d,14+22-i,10+i,2*i+1,1,3);
    FillHw(d,36,10+i,i+1,1,2);
    if (i<7) FillHw(d,36-i,10+i,2*i+1,1,15);
  }
  for(i=0;i<15;i++) FillHw(d,54-i,18+i,2*i+1,1,10);
  FillHw(d,13,34,60,2,11); FillHw(d,25,38,33,1,9);
  d->color=15; LabelHw(d,42,8,"HOLYWORLD");
  if (pauseHw) {
    FillHw(d,817,15,5,16,14); FillHw(d,826,15,5,16,14);
  } else {
    for(i=0;i<9;i++) FillHw(d,819+i,15+i,1,17-2*i,10);
  }
  if (toolHw==2) LabelHw(d,527,8,"SCENARIO");
  else LabelHw(d,527,8,"ZOOM    %dx",zoomHw/4);
}
U0 ControlsHw(CDC *d,HwWorld *w) {
  I64 i,y,c;
  FillHw(d,1024,48,3,768,0); FillHw(d,1027,48,1,768,7);
  FillHw(d,1029,49,249,61,1);
  FillHw(d,1030,110,249,2,7);
  BadgeHw(d,1240,80,3);
  for(i=0;i<2;i++) BadgeHw(d,1240,128+32*i,12-3*i);
  FillHw(d,1038,196,226,1,0); FillHw(d,1038,197,226,1,7);
  FillHw(d,1038,325,226,1,0); FillHw(d,1038,326,226,1,7);
  c=10; if (HwBlocked(w)) c=12;
  FillHw(d,1039,282,123,26,0); FillHw(d,1152,286,6,18,c);
  for(i=0;i<4;i++) {
    c=0; if (i<w->depth) c=11;
    FillHw(d,1236,247-i*8,22,6,c);
  }
  FillHw(d,1038,341,227,31,1);
  if (selHw==2) {
    FillHw(d,1231,350,24,10,6); FillHw(d,1232,349,22,3,14);
    d->color=15; GrCircle(d,1236,362,4); GrCircle(d,1250,362,4);
  } else BadgeHw(d,1236,349,12-3*selHw);
  for(i=0;i<9;i++) {
    y=512+i*32;
    BorderHw(d,1034,y-6,237,29,7,0);
    FillHw(d,1037,y-3,21,22,1);
    if (i==3) FillHw(d,1142,y-3,21,22,1);
    IconHw(d,1245,y-1,i);
  }
  d->color=15;
}
U0 EditorChromeHw(CDC *d) {
  I64 i,y;
  FillHw(d,1024,48,3,768,0);
  FillHw(d,1032,59,239,38,3);
  BadgeHw(d,1241,72,12-campHw*3);
  for(i=0;i<6;i++) {
    y=108+i*36;
    BorderHw(d,1034,y-7,237,32,9,0);
  }
  for(i=0;i<4;i++) {
    y=344+i*36;
    BorderHw(d,1034,y-7,237,32,9,0);
    if (i==3) IconHw(d,1243,y,0);
  }
  for(i=0;i<3;i++) BorderHw(d,1034,493+i*36,237,32,9,0);
  for(i=0;i<2;i++) {
    BorderHw(d,1034,617+i*36,237,32,9,0);
    FillHw(d,1034,701+i*36,237,32,3-i*2);
    BorderHw(d,1034,701+i*36,237,32,11,0);
  }
  d->color=15;
}
U0 FooterHw(CDC *d,HwWorld *w) {
  I64 i,c;
  FillHw(d,0,816,1280,1,7);
  if (toolHw!=2) {
    FillHw(d,0,818,1280,37,1);
    FillHw(d,0,854,1280,1,9);
    for(i=0;i<3 && i<w->events;i++) {
      c=7; if (!i) c=14;
      FillHw(d,5,860+i*24,4,15,c);
    }
  } else FillHw(d,0,818,1280,35,3);
  d->color=15;
}
