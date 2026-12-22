// Pixel art drawn at framebuffer resolution. The anchor of a settlement
// is always its simulation cell. Decorative geometry never enters routing.
U0 ShadeHw(CDC *d,I64 x,I64 y,I64 a,I64 b) {
  I64 i,j;
  for(j=0;j<b;j++)
    for(i=j%2;i<a;i+=2) PxHw(d,x+i,y+j,0);
}
U0 FieldHw(CDC *d,I64 x,I64 y,I64 z,I64 stage) {
  I64 a=36+2*z,b=18+2*z,i,j,k,p,q,h;
  ShadeHw(d,x-a+3,y+3,a*2,b);
  FillHw(d,x-a,y,2*a,b,0);
  FillHw(d,x-a+1,y+1,2*a-2,b-2,6);
  for(i=3;i<2*a-4;i+=6) {
    p=x-a+i;
    LineHw(d,p,y+2,p,y+b-3,0);
    for(j=5;j<b-2;j+=5) {
      q=y+j; h=PatternHw(i*13+j);
      if (stage==0) {
        if (h%3) PxHw(d,p+2,q,7);
      } else {
        k=10; if (stage>=3) k=14;
        LineHw(d,p+2,q,p+2,q-stage,k);
        LineHw(d,p+2,q-1,p+4,q-3,k);
        if (stage>=2) PxHw(d,p+1,q-2,k);
        if (stage>=3 && h%2) PxHw(d,p+2,q-4,15);
      }
    }
  }
  for(i=-a;i<a;i+=12) {
    FillHw(d,x+i,y-2,2,5,0); PxHw(d,x+i,y-2,7);
    FillHw(d,x+i,y+b-3,2,5,0); PxHw(d,x+i,y+b-3,7);
  }
  LineHw(d,x-a+1,y+1,x+a-2,y+1,7);
}
U0 CottageHw(CDC *d,I64 x,I64 y,I64 z,I64 id,I64 tick) {
  I64 r=17+z,h=15+z/2,roof=10+z,base=y+12,eave=base-h;
  I64 i,j,u,v,w,c=12,shade=4;
  if (id) {c=9; shade=1;}
  ShadeHw(d,x-r+4,base-3,2*r+7,9);
  // Raised stone foundation, plaster and half-timber frame.
  FillHw(d,x-r-1,eave,2*r+3,h+3,0);
  FillHw(d,x-r,eave,2*r,h,15);
  FillHw(d,x+r-8,eave,8,h,7);
  FillHw(d,x-r,base-3,2*r,4,8);
  for(i=-r;i<r-5;i+=6) FillHw(d,x+i,base-3,5,2,7);
  for(i=-1;i<=1;i+=2) {
    u=x+i*(r-3);
    FillHw(d,u-1,eave,3,h-2,6);
    LineHw(d,u,eave+8,u-7*i,eave+1,6);
    u=x+i*(r/2+2)-4;
    FillHw(d,u-1,eave+4,10,9,0);
    FillHw(d,u,eave+5,8,7,1);
    FillHw(d,u+1,eave+5,2,3,11);
    FillHw(d,u+4,eave+5,1,7,7);
    FillHw(d,u,eave+8,8,1,7);
    FillHw(d,u-2,eave+13,12,2,6);
  }
  FillHw(d,x-6,base-14,12,15,0);
  FillHw(d,x-5,base-13,9,13,6);
  for(i=-3;i<=3;i+=3) FillHw(d,x+i,base-12,1,11,0);
  FillHw(d,x+2,base-7,2,2,14);
  FillHw(d,x-7,base+1,14,2,7);
  // Chimney and a distinctive stepped roof, lit from the left.
  u=x+r/2; v=eave-roof-5;
  FillHw(d,u,v,8,roof,0); FillHw(d,u+1,v+2,5,roof-3,8);
  FillHw(d,u-1,v,10,2,7); PxHw(d,u+2,v+4,15);
  for(i=0;i<roof;i++) {
    w=r+5-(roof-i)*3/4; v=eave-roof+i;
    FillHw(d,x-w,v,2*w+1,1,0);
    FillHw(d,x-w+1,v,2*w-1,1,c);
    FillHw(d,x+w-w/3,v,w/3,1,shade);
    if (i%4==3) LineHw(d,x-w+1,v,x+w-1,v,shade);
    else for(j=-w+3+(i/4%2)*3;j<w-2;j+=7) PxHw(d,x+j,v,shade);
    PxHw(d,x-w+2,v,15);
  }
  FillHw(d,x-r-5,eave,2*r+11,2,0);
  FillHw(d,x-r+roof*3/4-5,eave-roof-1,2*(r+5-roof*3/4),2,0);
  // Gable above the entrance.
  for(i=0;i<10;i++) {
    FillHw(d,x-i,eave-7+i,2*i+1,1,6);
    if (i>1) FillHw(d,x-i+2,eave-7+i,2*i-3,1,15);
  }
  FillHw(d,x-2,eave-2,5,4,0); PxHw(d,x,eave-1,14);
  u=x-r-6; v=eave-roof-5;
  FillHw(d,u,v,2,roof+10,0);
  for(i=0;i<13;i++) {
    j=(i+tick/4)%8/4;
    FillHw(d,u-13+i,v+1+j,1,8,shade);
    FillHw(d,u-13+i,v+1+j,1,6,c);
    if (id && i>4 && i<8) FillHw(d,u-13+i,v+2+j,1,4,15);
    if (!id) PxHw(d,u-13+i,v+3+j,15);
  }
  FillHw(d,u-1,v-2,4,3,14);
}
U0 PersonHw(CDC *d,I64 x,I64 y,I64 id,I64 phase) {
  I64 c=12,step=phase%2;
  if (id) c=9;
  ShadeHw(d,x-4,y,10,3);
  FillHw(d,x-3-step,y-4,3,5,0); FillHw(d,x+1+step,y-4,3,5,0);
  FillHw(d,x-4,y-11,9,8,0); FillHw(d,x-3,y-10,7,6,c);
  FillHw(d,x-1,y-10,2,3,15); FillHw(d,x-3,y-6,7,1,6);
  FillHw(d,x-5,y-9+step,2,4,14); FillHw(d,x+4,y-8-step,2,4,14);
  FillHw(d,x-3,y-16,7,6,0); FillHw(d,x-2,y-15,5,5,15);
  PxHw(d,x+1,y-13,0); FillHw(d,x-3,y-18,7,3,6);
  FillHw(d,x-5,y-16,11,2,14); FillHw(d,x-2,y-18,5,1,14);
}
U0 BagHw(CDC *d,I64 x,I64 y) {
  FillHw(d,x+1,y,5,2,14); FillHw(d,x+2,y+2,3,2,0);
  FillHw(d,x,y+4,7,7,0); FillHw(d,x+1,y+3,5,7,6);
  FillHw(d,x+1,y+4,4,5,14); FillHw(d,x+1,y+5,1,3,15);
}
U0 LogHw(CDC *d,I64 x,I64 y,I64 length) {
  FillHw(d,x,y,length,5,0); FillHw(d,x+1,y+1,length-2,3,6);
  FillHw(d,x+2,y+1,length-5,1,7);
  FillHw(d,x+length-4,y+1,3,3,14); PxHw(d,x+length-3,y+2,6);
}
U0 VillageHw(CDC *d,HwWorld *w,I64 i,I64 z) {
  I64 x=2*XHw(w->camp[i]),y=2*YHw(w->camp[i]),j,u,v,t=w->tick;
  I64 a=36+2*z,base=y-45-4*z;
  if (x< -90 || x>1114 || y< -70 || base>816) return;
  FieldHw(d,x,base,z,w->crop[i]);
  if (w->city[i]) {
    CottageHw(d,x-45,y-24,z,i%2,t);
    CottageHw(d,x+45,y-24,z,i%2,t);
  }
  CottageHw(d,x,y,z,i%2,t);
  for(j=0;j<MinI64(4,w->families[i]);j++) {
    u=x-28-z-j*12; v=y+9-Abs((t+j*5)%24-12);
    PersonHw(d,u,v,i,t/2+j);
  }
  for(j=0;j<MinI64(10,w->grain[i]/4);j++)
    BagHw(d,x-40+j*8,y+18);
  for(j=0;j<MinI64(4,w->wood[i]/4);j++)
    LogHw(d,x+a-9,y+7-j*4,17);
  FillHw(d,x-64,y+34,128,22,0);
  FillHw(d,x-63,y+35,3,20,12-(i%2)*3);
  d->color=15;
  LabelHw(d,x/2-28,y/2+19,"V%d F%d",i+1,w->families[i]);
}
U0 WagonHw(CDC *d,HwWorld *w) {
  I64 x=2*XHw(w->pos),y=2*YHw(w->pos),i,j,u,v,flip=1;
  if (!w->cart || x< -45 || x>1045 || y<32 || y>823) return;
  if (w->leg==2) flip=-1;
  ShadeHw(d,x-2,y+15,37,5);
  LineHw(d,x+15,y+9,x+15+flip*23,y+4,0);
  LineHw(d,x+15,y+10,x+15+flip*23,y+5,6);
  FillHw(d,x-2,y-3,34,17,0); FillHw(d,x,y-2,30,14,6);
  if (w->load) for(i=0;i<4;i++) BagHw(d,x+i*7+1,y-10-i%2*2);
  if (w->logs) for(i=0;i<3;i++) LogHw(d,x+i,y-3-i*4,31-2*i);
  for(i=0;i<3;i++) {
    FillHw(d,x,y+i*4,30,1,7); FillHw(d,x,y+i*4+3,30,1,0);
  }
  for(i=0;i<3;i++) FillHw(d,x+i*13+1,y-2,2,13,8);
  for(i=0;i<2;i++) {
    u=x+5+i*20; v=y+13;
    d->color=0; GrCircle(d,u,v,6); GrCircle(d,u,v,5);
    d->color=7; GrCircle(d,u,v,4);
    j=0; if (w->leg && !w->waiting) j=w->tick%2*3;
    LineHw(d,u-4+j,v-j,u+4-j,v+j,0);
    LineHw(d,u+j,v-4+j,u-j,v+4-j,0);
    FillHw(d,u-1,v-1,3,3,14);
  }
  if (w->waiting) {
    FillHw(d,x+9,y-30,12,15,0);
    FillHw(d,x+13,y-28,4,7,14); FillHw(d,x+13,y-19,4,2,14);
  }
}
U0 RainHw(CDC *d,HwWorld *w) {
  I64 i,x,y,h,t=w->tick;
  for(i=0;i<86;i++) {
    h=PatternHw(i*97);
    x=2*XHw(HW_FORD)-128+(h+t/2)%256;
    y=59+((h>>3)+t*(7+i%5))%213;
    if (x>4 && x<1020) {
      LineHw(d,x,y,x-2,y+4+h%6,11);
      if (i%3==0) PxHw(d,x,y,15);
      if (y>253) {PxHw(d,x-4,y+8,11); PxHw(d,x+1,y+7,11);}
    }
  }
}
