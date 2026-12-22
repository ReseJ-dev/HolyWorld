// Stable command ID = insertion index. Cancelled slots stay in the log.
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
  return HwSlotIO(w,write,"T:/Civ/StartA.sav","T:/Civ/StartB.sav");
}
