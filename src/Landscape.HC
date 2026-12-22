// Native pixel primitives. All variation is a pure function of location.
U0 PxHw(CDC *d,I64 x,I64 y,I64 c) {d->color=c; GrPlot(d,x,y);}
U0 FillHw(CDC *d,I64 x,I64 y,I64 a,I64 b,I64 c) {
  d->color=c; GrRect(d,x,y,a,b);
}
U0 LineHw(CDC *d,I64 x,I64 y,I64 u,I64 v,I64 c) {
  d->color=c; GrLine(d,x,y,u,v);
}
I64 PatternHw(I64 n) {
  n=((n+913)*1103515245+12345)&0x7FFFFFFF;
  return ((n>>11)^n)&0xFFFF;
}
CDC *landHw,*pineHw[9];
I64 rippleCountHw,rippleXHw[HW_N],rippleYHw[HW_N],rippleSeedHw[HW_N];
U8 savedTilesHw[HW_N];
I64 prevCXHw=-1,prevCYHw,prevZHw,prevAHw,prevBHw;
U0 MakeFirHw(I64 z,I64 style,I64 slot) {
  I64 n=z*2,h=3*z+style*z/3,x=z,y,i,j,r,t,span;
  CDC *d=DCNew(n,h);
  pineHw[slot]=d;
  MemSet(d->body,TRANSPARENT,d->width_internal*h);
  // Foot shadow, forked trunk, then branch tiers from bottom to top.
  for(i=0;i<z/2;i++)
    for(j=-z/2;j<z-1;j++)
      if ((i+j)&1) PxHw(d,x+j,h-1-i,0);
  FillHw(d,x-z/6-1,h-z,z/3+2,z-1,0);
  FillHw(d,x-z/6,h-z,MaxI64(1,z/5),z-2,6);
  for(t=3;t>=0;t--) {
    y=t*(h-z/2)/6;
    span=(h-z/2)/3+t*z/10;
    for(i=0;i<span;i++) {
      r=MinI64(z-1,(i*(z*2+t*z/2))/(span*4)+i%3/2);
      j=x+(t%2)*(style-1);
      FillHw(d,j-r,y+i,2*r+1,1,0);
      if (i<span-1 && r) {
        FillHw(d,j-r,y+i,2*r,1,2);
        FillHw(d,j-r,y+i,1+r/2,1,10);
        if (r>2 && i%3==0) FillHw(d,j+1,y+i,r-1,1,3);
        if (z==4) PxHw(d,j,y+i,10);
        if (r>2 && i%3==1) PxHw(d,j-1,y+i,10);
      }
    }
  }
  PxHw(d,x,0,10);
}
U0 InitLandscapeHw() {
  I64 i;
  landHw=DCNew(1024,768);
  landHw->flags|=DCF_NO_TRANSPARENTS;
  for(i=0;i<3;i++) {
    MakeFirHw(4,i,i); MakeFirHw(8,i,3+i); MakeFirHw(16,i,6+i);
  }
}
Bool WaterHw(HwWorld *w,I64 p) {
  return p>=0 && p<HW_N && (w->terrain[p]==1 || w->terrain[p]==3);
}
U0 GrassHw(CDC *d,I64 x,I64 y,I64 n,I64 seed,Bool fertile) {
  I64 a,b,i,h;
  if (fertile) FillHw(d,x,y,n,n,10);
  for(i=0;i<n*n/130+1;i++) {
    h=PatternHw(seed+i*371);
    a=x+2+h%(n-4); b=y+2+(h>>7)%(n-4);
    if (fertile) {
      LineHw(d,a-1,b-1,a,b+1,2); PxHw(d,a+1,b,2);
    } else if (h%7<2) {
      PxHw(d,a,b,10); PxHw(d,a+1,b-1,10);
      if (h%4==0) {PxHw(d,a-2,b-1,10); PxHw(d,a-1,b,10);}
      if (h%29==0) {
        FillHw(d,a-1,b-3,3,2,15); PxHw(d,a,b-2,14);
        PxHw(d,a-2,b,14); PxHw(d,a+2,b-1,15);
      }
    } else if (h%67==0) {
      FillHw(d,a-1,b,4,2,8); FillHw(d,a,b-1,2,1,7);
    }
  }
}
// Join neighbouring rows at their shared midpoint, including the two
// outer cells of the five-tile ford. This is purely a visual contour.
I64 BendHw(HwWorld *w,I64 p,I64 side,I64 adj) {
  I64 q=p+adj;
  if (q<0 || q>=HW_N || p%128==0 || p%128==127) return 0;
  if (!WaterHw(w,q) && WaterHw(w,q-side)) return -side;
  if (WaterHw(w,q+side)) return side;
  return 0;
}
U0 RiverHw(CDC *d,HwWorld *w,I64 p,I64 last,I64 x,I64 y,I64 n) {
  I64 a,b,i,j,h,adj,shore,yy,s,u,r;
  for(i=0;i<n;i++) {
    adj=-128; j=n/2-i;
    if (i>=n/2) {adj=128; j=i-n/2;}
    yy=y+i; h=PatternHw((p/128*n+i)/4);
    a=x+BendHw(w,p,-1,adj)*j+h%3-1;
    b=x+(last-p+1)*n-1+BendHw(w,last,1,adj)*j+(h>>5)%3-1;
    if (w->terrain[p]==3 && last==p+4) {a=x; b=x+5*n-1;}
    if (a<=b && b>=0 && a<1024) {
      LineHw(d,a,yy,b,yy,1);
      for(s=-1;s<=1;s+=2) {
        shore=a; if (s==1) shore=b;
        r=MinI64((b-a)/3,n/2+h%3);
        u=shore-s*r;
        LineHw(d,shore,yy,u,yy,9);
        PxHw(d,shore,yy,0); PxHw(d,shore-s,yy,6);
        if (i%3) PxHw(d,shore-2*s,yy,3);
        if (h%7==1) PxHw(d,u,yy,11);
      }
    }
  }
}
U0 TrackHw(CDC *d,I64 x,I64 y,I64 n,I64 p) {
  I64 i,r,h;
  r=MaxI64(3,n*3/8); y+=n/2;
  for(i=0;i<n;i++) {
    h=PatternHw(p*n+i);
    FillHw(d,x+i,y-r+h%2,1,2*r,6);
    if (h%3) {
      PxHw(d,x+i,y-r/2,7); PxHw(d,x+i,y+r/2,7);
    }
    if (h%7==0) PxHw(d,x+i,y+r,8);
    if (h%11==0) PxHw(d,x+i,y,14);
  }
}
U0 BakeHw(HwWorld *w,I64 z,I64 camX,I64 camY) {
  I64 x,y,u,v,p,k,n=2*z,h,slot=0,last;
  CDC *tree;
  if (z==8) slot=3;
  if (z==16) slot=6;
  MemSet(landHw->body,0,1024*768);
  rippleCountHw=0;
  for(y=0;y<768;y+=n)
    for(x=0;x<1024;x+=n) {
      u=camX+(x-512)/n; v=camY+(y-384)/n;
      if (u>=0 && u<128 && v>=0 && v<128) {
        p=v*128+u; k=w->terrain[p];
        if (k==1 && u>0 && u<127 && WaterHw(w,p-1) && WaterHw(w,p+1)) {
          rippleXHw[rippleCountHw]=x;
          rippleYHw[rippleCountHw]=y+48;
          rippleSeedHw[rippleCountHw++]=PatternHw(p);
        }
        FillHw(landHw,x,y,n,n,2);
        GrassHw(landHw,x,y,n,p,k==4);
        if (!k && v==64 && w->camp[0]/128==64 && w->camp[1]/128==64 &&
            p>w->camp[0] && p<w->camp[1]) TrackHw(landHw,x,y,n,p);
      }
    }
  for(y=0;y<768;y+=n) {
    v=camY+(y-384)/n;
    if (v>=0 && v<128) {
      for(u=0;u<128;u++) {
        p=v*128+u;
        if (WaterHw(w,p)) {
          last=p;
          while (last%128<127 && WaterHw(w,last+1)) last++;
          x=512+(u-camX)*n;
          if (x+(last-p+2)*n>0 && x<1024+n) RiverHw(landHw,w,p,last,x,y,n);
          u=last%128;
        }
      }
    }
  }
  // Draw foliage after the ground so adjacent tiles cannot cut off crowns.
  for(y=0;y<768+n;y+=n)
    for(x=0;x<1024;x+=n) {
      u=camX+(x-512)/n; v=camY+(y-384)/n;
      if (u>=0 && u<128 && v>=0 && v<128) {
        p=v*128+u;
        if (w->terrain[p]==2) {
          h=PatternHw(p);
          tree=pineHw[slot+h%3];
          GrBlot(landHw,x,y+n-tree->height,tree);
        }
      }
    }
  prevCXHw=camX; prevCYHw=camY; prevZHw=z;
  prevAHw=w->camp[0]; prevBHw=w->camp[1];
  MemCpy(savedTilesHw,w->terrain,HW_N);
}
U0 FordHw(CDC *d,HwWorld *w,I64 x,I64 y,I64 n) {
  I64 i,j,u,v;
  if (!HwBlocked(w)) {
    for(i=0;i<5*n;i+=MaxI64(4,n/2)) {
      j=MaxI64(4,n/2);
      u=x+i; v=y+n/2+(i/j%2)*2;
      FillHw(d,u,v-j/2,j,j,0);
      FillHw(d,u,v-j/2,j-1,j-2,6);
      FillHw(d,u+1,v-j/2,j-2,2,7);
      PxHw(d,u+1,v,14);
    }
  }
  for(i=0;i<2;i++) {
    u=x+i*(5*n-2);
    for(j=0;j<2;j++) {
      v=y+j*(n-2);
      FillHw(d,u-1,v-4,4,7,0); FillHw(d,u,v-4,2,6,6);
      FillHw(d,u-1,v-5,4,2,14);
    }
    if (HwBlocked(w)) {
      FillHw(d,u-2,y-6,5,n+6,0);
      FillHw(d,u-1,y-6,3,n+5,6);
      FillHw(d,u-7,y-14,15,15,0);
      FillHw(d,u-6,y-13,13,13,4);
      for(j=-1;j<=1;j++) {
        LineHw(d,u-4+j,y-11,u+4+j,y-3,15);
        LineHw(d,u+4+j,y-11,u-4+j,y-3,15);
      }
      if (w->depth>2) {
        for(j=0;j<6;j++) {
          v=(w->tick+j*7)%(n+9);
          FillHw(d,u+(1-i*2)*(j*2+4),y+v-4,3,1,11);
        }
      }
    }
  }
}
U0 LandscapeHw(CDC *d,HwWorld *w,I64 z) {
  I64 n=2*z,x,y,u,v,i,h,t=w->tick/2;
  if (prevCXHw!=cxHw || prevCYHw!=cyHw || prevZHw!=z ||
      prevAHw!=w->camp[0] || prevBHw!=w->camp[1] ||
      MemCmp(savedTilesHw,w->terrain,HW_N)) BakeHw(w,z,cxHw,cyHw);
  GrBlot(d,0,48,landHw);
  for(i=0;i<rippleCountHw;i++) {
    h=rippleSeedHw[i];
    if ((h+t/3)%5<2) {
      u=rippleXHw[i]+1+(h+t)%MaxI64(2,n/3);
      v=rippleYHw[i]+2+(h/5+t)%(n-4);
      FillHw(d,u,v,n/3,1,11); PxHw(d,u+n/3,v-1,9);
    }
  }
  x=2*XHw(HW_FORD)-2*n; y=2*YHw(HW_FORD);
  if (y>=48 && y<816 && x<1024 && x+5*n>0) FordHw(d,w,x,y,n);
}
