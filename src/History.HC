// Story locations are historical. Family IDs follow the household lineage.
U0 HwStory(HwWorld *w,I64 k,I64 p,I64 f,I64 from) {
  I64 n=w->stories++%HW_HISTORY;
  w->date[n]=w->tick; w->story[n]=k; w->site[n]=p;
  w->who[n]=f; w->source[n]=from;
}
U0 HwFounders(HwWorld *w) {
  I64 i,j;
  for(i=0;i<w->towns;i++)
    for(j=0;j<w->families[i] && w->houses<HW_HOUSES;j++) {
      w->parent[w->houses]=-1;
      w->home[w->houses++]=i;
    }
  for(i=0;i<HW_N;i++) if (w->terrain[i]==2) w->timber[i]=16;
}
I64 HwDistance(I64 a,I64 b) {
  return Abs(a%128-b%128)+Abs(a/128-b/128);
}
// Local woodland only. Walk reachable land, never harvest across the river.
I64 HwForest(HwWorld *w,I64 start) {
  I64 a=0,b=1,p,q,d;
  MemSet(hwPrev,255,sizeof(hwPrev));
  hwTodo[0]=start; hwPrev[start]=start;
  while (a<b) {
    p=hwTodo[a++];
    if (w->timber[p]) return p;
    if (HwDistance(p,start)>=12) goto farther;
    for(d=0;d<4;d++) {
      q=p+1;
      if (d==1) q=p-1;
      if (d==2) q=p+128;
      if (d==3) q=p-128;
      if (q<0 || q>=HW_N || Abs(q%128-p%128)>1 ||
          w->terrain[q]==1 || w->terrain[q]==3 || hwPrev[q]!=-1) goto skip_tree;
      hwPrev[q]=p; hwTodo[b++]=q;
skip_tree:;
    }
farther:;
  }
  return -1;
}
U0 HwLog(HwWorld *w,I64 i) {
  I64 p=w->tree[i];
  if (p<0) return;
  if (!w->timber[p]) {
    p=HwForest(w,w->camp[i]); w->tree[i]=p;
    if (p<0) {HwStory(w,14,w->camp[i],-1,i); return;}
  }
  w->wood[i]++; w->cut++;
  if (!--w->timber[p]) {
    w->terrain[p]=0; w->sapling[p]=24;
  }
}
I64 HwFamily(HwWorld *w,I64 i,I64 key) {
  I64 j,f;
  for(j=0;j<w->houses;j++) {
    f=(j+key)%w->houses;
    if (w->home[f]==i) return f;
  }
  return -1;
}
I64 HwDestination(HwWorld *w,I64 i,I64 key) {
  I64 j,p,k,best=-1,score=0,n;
  // Seek spare food and fuel in reachable smaller communities.
  for(j=0;j<w->towns;j++) {
    n=w->wood[j]+MinI64(60,w->grain[j])-10*w->families[j];
    if (i!=j && w->families[j]<7 && w->tree[j]>=0 && n>score &&
        HwNext(w,w->camp[i],w->camp[j])>=0) {best=j; score=n;}
  }
  if (best>=0 && w->families[i]<8) return best;
  if (w->towns>=HW_TOWNS || w->wood[i]<10 || w->grain[i]<20) return best;
  for(k=0;k<256;k++) {
    p=(key*137+k*7919)&16383;
    if (w->terrain[p] || HwDistance(p,w->camp[i])>42) goto unsuitable;
    for(j=0;j<w->towns;j++) if (HwDistance(p,w->camp[j])<19) goto unsuitable;
    if (HwForest(w,p)<0 || HwNext(w,w->camp[i],p)<0) goto unsuitable;
    j=w->towns++; w->camp[j]=p;
    w->grain[i]-=16; w->grain[j]=16;
    w->wood[i]-=10; w->built+=10; w->reserve[j]=20;
    return j;
unsuitable:;
  }
  return best;
}
U0 HwYear(HwWorld *w) {
  I64 i,j,f,k,n,t=w->towns,yr=w->tick/1440,need;
  I64 prior=w->houses;
  U8 moved[HW_HOUSES];
  MemSet(moved,0,sizeof(moved));
  for(i=0;i<HW_N;i++) if (w->sapling[i] && !--w->sapling[i]) {
    for(j=0;j<t;j++) if (w->camp[j]==i) goto occupied;
    w->timber[i]=16; w->terrain[i]=2; w->regrown+=16;
occupied:;
  }
  for(i=0;i<t;i++) {
    if (w->tree[i]<0) {
      w->tree[i]=HwForest(w,w->camp[i]);
      if (w->tree[i]>=0) HwStory(w,17,w->camp[i],-1,i);
    }
    n=w->families[i];
    if (!n) goto next_place;
    need=MaxI64(0,w->grain[i]-72*n);
    w->spoiled+=need; w->grain[i]-=need;
    k=(w->seed*97+yr*313+i*71+w->camp[i]*17)&65535;
    k=((k*1103515245+12345)>>12)&65535;
    need=MinI64(w->wood[i],2*n);
    w->wood[i]-=need; w->fuel+=need;
    w->yieldLoss[i]=0;
    if (k%9==0) {w->yieldLoss[i]=4; HwStory(w,15,w->camp[i],-1,i);}
    w->stress[i]=need<2*n || w->grain[i]<n*6 || w->tree[i]<0;
    if (n>1 && (w->stress[i] || n>=8)) {
      f=HwFamily(w,i,k);
      if (f>=0 && f<prior && !moved[f]) {
        j=HwDestination(w,i,k);
        if (j>=0) {
          w->home[f]=j; moved[f]=1; w->moves++;
          w->families[i]--; w->families[j]++;
          HwStory(w,11+(w->families[j]==1),w->camp[j],f,i);
        }
      }
    } else if (!w->stress[i] && n<8 && w->houses<HW_HOUSES &&
               w->grain[i]>=32 && w->wood[i]>=6 && k%4==0) {
      f=w->houses; w->parent[f]=HwFamily(w,i,k);
      w->born[f]=yr; w->home[f]=i; w->houses++; w->families[i]++;
      w->wood[i]-=6; w->built+=6;
      HwStory(w,10,w->camp[i],f,i);
    }
    if (!w->city[i] && w->families[i]>=7 && w->wood[i]>=20) {
      w->city[i]=1; w->wood[i]-=20; w->built+=20;
      HwStory(w,13,w->camp[i],-1,i);
    }
next_place:;
  }
}
