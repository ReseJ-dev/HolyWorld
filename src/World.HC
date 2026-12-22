#define HW_N 16384
#define HW_FORD 8256
#define HW_OPEN 1
#define HW_CLOSE 2
#define HW_RAIN 3
#define HW_TOWNS 16
#define HW_HOUSES 192
#define HW_HISTORY 2048
class HwWorld {
  I64 version,seed,tick,revision,closed,depth,wet;
  I64 camp[HW_TOWNS],grain[HW_TOWNS],wood[HW_TOWNS],families[HW_TOWNS],reserve[HW_TOWNS],crop[HW_TOWNS];
  I64 food,seeds,harvest,cut,built,cart,pos,load,logs,leg,waiting;
  I64 departed,arrived,returned,contact,delay;
  I64 count,due[64],kind[64],status[64];
  I64 events,when[64],what[64],where[64];
  I64 towns,houses,home[HW_HOUSES],parent[HW_HOUSES],born[HW_HOUSES];
  I64 city[HW_TOWNS],tree[HW_TOWNS],stress[HW_TOWNS],yieldLoss[HW_TOWNS];
  I64 stories,date[HW_HISTORY],story[HW_HISTORY],site[HW_HISTORY],who[HW_HISTORY],source[HW_HISTORY];
  I64 choices,oracle,moves,fuel,failedRoute;
  I64 spoiled,regrown;
  U8 sapling[HW_N];
  U8 timber[HW_N];
  U8 terrain[HW_N];
};
U0 HwEvent(HwWorld *w,I64 kind,I64 pos) {
  I64 i=w->events++%64;
  w->when[i]=w->tick; w->what[i]=kind; w->where[i]=pos;
}
U0 HwInit(HwWorld *w,I64 seed=17) {
  I64 i,x,y,river,rng=seed;
  MemSet(w,0,sizeof(HwWorld));
  w->towns=2; w->version=2; w->seed=seed;
  for(i=0;i<HW_N;i++) {
    x=i%128; y=i/128;
    river=64+ToI64(4*Sin((y-64)*0.18));
    rng=(rng*1664525+1013904223)&0xFFFFFFFF;
    if (Abs(x-river)<=2) w->terrain[i]=1;
    else if (Abs(y-64)>4 && (rng>>24)<28+20*Sin(x*0.4)+14*Cos(y*0.5))
      w->terrain[i]=2;
    if (y==64 && Abs(x-64)<=2) w->terrain[i]=3;
  }
  w->camp[0]=8236; w->camp[1]=8276;
  w->grain[0]=32+seed%5; w->grain[1]=10;
  w->wood[1]=18; w->families[0]=w->families[1]=1;
  w->reserve[0]=24; w->reserve[1]=20;
  w->pos=w->camp[0];
}
Bool HwQueue(HwWorld *w,I64 tick,I64 kind) {
  I64 i=w->count;
  if (tick<=w->tick || i>=64 || kind<1 || kind>5) return FALSE;
  w->due[i]=tick; w->kind[i]=kind; w->count++;
  return TRUE;
}
Bool HwBlocked(HwWorld *w) {return w->closed || w->depth>2;}
Bool HwPass(HwWorld *w,I64 p) {
  return p>=0 && p<HW_N && w->terrain[p]!=1 &&
    (w->terrain[p]!=3 || !HwBlocked(w));
}
// Breadth-first search. Scratch storage never enters a save.
I64 hwTodo[HW_N],hwPrev[HW_N];
I64 HwNext(HwWorld *w,I64 start,I64 goal) {
  I64 a=0,b=1,p,q,d;
  if (start==goal) return start;
  MemSet(hwPrev,255,sizeof(hwPrev));
  hwTodo[0]=start; hwPrev[start]=start;
  while (a<b) {
    p=hwTodo[a++];
    for(d=0;d<4;d++) {
      if (d==0) q=p+1;
      if (d==1) q=p-1;
      if (d==2) q=p+128;
      if (d==3) q=p-128;
      if (Abs(q%128-p%128)>1 || !HwPass(w,q) || hwPrev[q]!=-1) goto skip;
      hwPrev[q]=p;
      if (q==goal) {
        while (hwPrev[q]!=start) q=hwPrev[q];
        return q;
      }
      hwTodo[b++]=q;
skip:;
    }
  }
  return -1;
}
#include "T:/Civ/src/History.HC"
U0 HwWeather(HwWorld *w) {
  I64 i,t=w->tick,old=HwBlocked(w);
  w->depth=0;
  if (w->wet) w->wet--;
  for(i=0;i<w->count;i++) {
    if (!w->status[i] && w->due[i]==t) {
      w->status[i]=1;
      if (w->kind[i]==HW_OPEN) w->closed=0;
      if (w->kind[i]==HW_CLOSE) w->closed=1;
      if (w->kind[i]==HW_RAIN) w->wet=36;
      if (w->kind[i]==4 || w->kind[i]==5) {
        w->yieldLoss[w->kind[i]-4]=6;
        HwStory(w,16,w->camp[w->kind[i]-4],-1,w->kind[i]-4);
      } else {
        HwEvent(w,w->kind[i],HW_FORD);
        HwStory(w,w->kind[i],HW_FORD,-1,-1);
      }
    }
    if (w->kind[i]==HW_RAIN && w->status[i]==1 &&
        t>=w->due[i]+4 && t<w->due[i]+28) w->depth=4;
  }
  if (old!=HwBlocked(w)) w->revision++;
}
U0 HwMove(HwWorld *w) {
  I64 goal,q;
  if (!w->leg) return;
  if (w->waiting && w->failedRoute==w->revision+1) {
    w->delay++; return;
  }
  goal=w->camp[w->leg==1];
  q=HwNext(w,w->pos,goal);
  if (q<0) {
    if (!w->waiting) HwEvent(w,5,w->pos);
    w->failedRoute=w->revision+1;
    w->waiting=1; w->delay++; return;
  }
  if (w->waiting) HwEvent(w,6,w->pos);
  w->waiting=0; w->pos=q;
  if (q!=goal) return;
  if (w->leg==1) {
    w->grain[1]+=w->load; w->load=0;
    w->arrived=w->tick;
    if (!w->contact) {w->contact=w->tick; HwStory(w,7,q,-1,0);}
    w->wood[1]-=4; w->logs=4; w->leg=2;
    HwEvent(w,7,q);
  } else {
    w->wood[0]+=w->logs; w->logs=0; w->leg=0;
    w->returned=w->tick; HwEvent(w,8,q);
  }
}
U0 HwDay(HwWorld *w) {
  I64 i,n;
  for(i=0;i<w->towns;i++) {
    if (!w->families[i]) goto next_camp;
    if (w->crop[i]) {
      if (++w->crop[i]>=4) {
        n=6+6*(w->wet>0)+2*(w->terrain[w->camp[i]]==4); n=MaxI64(0,n-w->yieldLoss[i])*MinI64(8,w->families[i]);
        w->grain[i]+=n;
        w->harvest+=n; w->crop[i]=0; HwEvent(w,9,w->camp[i]);
      }
    }
    n=MinI64(w->grain[i],w->families[i]);
    w->grain[i]-=n; w->food+=n;
    if (!w->crop[i] && w->grain[i]>=2) {
      w->grain[i]-=2; w->seeds+=2; w->crop[i]=1;
    }
    if (w->wood[i]<48) HwLog(w,i);
next_camp:;
  }
  if (!w->cart && w->wood[0]>=3 && w->families[0]) {
    w->wood[0]-=3; w->built+=3; w->cart=1;
  }
}
U0 HwStep(HwWorld *w) {
  if (!w->tick) HwFounders(w);
  w->tick++;
  HwWeather(w); HwMove(w);
  if (!(w->tick%12)) HwDay(w);
  if (!(w->tick%1440)) HwYear(w);
  if (w->cart && !w->leg && w->failedRoute!=w->revision+1 && w->grain[0]>=w->reserve[0]+8 &&
      w->grain[1]<w->reserve[1] && w->wood[1]>=4) {
    if (HwNext(w,w->camp[0],w->camp[1])<0) {
      w->failedRoute=w->revision+1; return;
    }
    w->grain[0]-=8; w->load=8; w->leg=1;
    w->departed=w->tick; HwEvent(w,4,w->pos);
  }
}
U0 HwUntil(HwWorld *w,I64 t) {while (w->tick<t) HwStep(w);}
