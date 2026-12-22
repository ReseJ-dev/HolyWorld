U64 HwCheck(HwWorld *w) {
  I64 i;
  U64 h=17;
  U8 *p=w;
  for (i=0;i<sizeof(HwWorld);i++) h=h*31+p[i];
  return h;
}
class HwSlot {I64 generation; HwWorld world; U64 check;};
HwSlot hwA,hwB;
I64 HwRead(U8 *name,HwSlot *s) {
  I64 size=0;
  U8 *buf;
  if (!FileFind(name)) return 0;
  buf=FileRead(name,&size);
  if (!buf) return 0;
  if (size==sizeof(HwSlot)) MemCpy(s,buf,size);
  Free(buf);
  if (size!=sizeof(HwSlot) || s->world.version!=2 ||
      s->check!=(HwCheck(&s->world)^s->generation)) return 0;
  return s->generation;
}
Bool HwSlotIO(HwWorld *w,Bool write,U8 *a="T:/Civ/A2.sav",U8 *b="T:/Civ/B2.sav") {
  I64 x=HwRead(a,&hwA),y=HwRead(b,&hwB);
  HwSlot *s=&hwA;
  U8 *name=a;
  if (!write) {
    if (!x && !y) return FALSE;
    if (y>x) s=&hwB;
    MemCpy(w,&s->world,sizeof(HwWorld)); return TRUE;
  }
  if (x>y) name=b;
  s->generation=MaxI64(x,y)+1;
  MemCpy(&s->world,w,sizeof(HwWorld));
  s->check=HwCheck(w)^s->generation;
  FileWrite(name,s,sizeof(HwSlot));
  return HwRead(name,&hwB)==s->generation;
}
