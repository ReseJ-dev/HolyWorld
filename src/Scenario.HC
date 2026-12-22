// Stable command ID = insertion index. Cancelled slots stay in the log.
// The checkpoint already contains pending commands. Append only newer IDs.
Bool HwReplayFrom(HwWorld *start,HwWorld *end,HwWorld *out) {
  I64 i;
  if (out==start || out==end || start->tick>end->tick ||
      start->count>end->count || start->version!=end->version) return FALSE;
  MemCpy(out,start,sizeof(HwWorld));
  for (i=start->count;i<end->count;i++) {
    if (!HwQueue(out,end->due[i],end->kind[i])) return FALSE;
    if (end->status[i]==2) out->status[i]=2;
  }
  return TRUE;
}
Bool HwChange(HwWorld *w,I64 id,I64 date) {
  if (id<0 || id>=w->count || w->status[id]) return FALSE;
  if (!date) w->status[id]=2;
  else if (date>w->tick) w->due[id]=date;
  else return FALSE;
  return TRUE;
}
I64 HwPending(HwWorld *w,I64 after=-1) {
  I64 i,best=-1;
  for(i=0;i<w->count;i++) {
    if (!w->status[i] &&
        (after<0 || w->due[i]>w->due[after] ||
         (w->due[i]==w->due[after] && i>after)) &&
        (best<0 || w->due[i]<w->due[best])) best=i;
  }
  return best;
}
Bool HwBrush(HwWorld *w,I64 p,I64 brush,I64 camp) {
  if (w->tick || p<0 || p>=HW_N || camp<0 || camp>1) return FALSE;
  if (w->terrain[p]==3 || p==w->camp[0] || p==w->camp[1]) return FALSE;
  if (!brush) {
    if (!HwPass(w,p)) return FALSE;
    w->camp[camp]=p;
    w->pos=w->camp[0];
  } else {
    if (brush<1 || brush>3) return FALSE;
    if (brush==1) w->terrain[p]=1;
    if (brush==2) w->terrain[p]=0;
    if (brush==3) w->terrain[p]=4;
  }
  w->revision++;
  return TRUE;
}
Bool HwScenario(HwWorld *w,Bool write) {
  if (write && w->tick) return FALSE;
  return HwSlotIO(w,write,"T:/Civ/StartA2.sav","T:/Civ/StartB2.sav");
}


// Resolve once at launch. Replay copies the resolved command and never rolls.
Bool HwOracle(HwWorld *w) {
  I64 n=0,i,r;
  if (!w->choices || w->oracle) return TRUE;
  if (w->tick || w->count>=64) return FALSE;
  for(i=0;i<5;i++) if (w->choices & (1<<i)) n++;
  if (!n) return FALSE;
  r=((RandI64()^ToI64(tS*1000000))&0x7FFFFFFF)%n;
  for(i=0;i<5;i++) if (w->choices & (1<<i)) {
    if (!r) {
      if (!HwQueue(w,54,i+1)) return FALSE;
      w->oracle=i+1; return TRUE;
    }
    r--;
  }
  return FALSE;
}
