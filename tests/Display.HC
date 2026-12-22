#include "T:/Civ/src/World.HC"
#include "T:/Civ/src/Save.HC"
#include "T:/Civ/src/Scenario.HC"
#include "T:/Civ/src/View.HC"
U0 DisplayHw() {
  CDC *dc=DCNew(GR_WIDTH,GR_HEIGHT);
  I64 x,y,n=0,detail=0,z;
  if (PanelHw(550,356)!='e' || PanelHw(600,306)!='l') return;
  HwInit(&game);
  InitViewHw;
  for(z=4;z<=16;z*=2) {
    zoomHw=z;
    DrawHw(Fs,dc);
    if (GrPeek0(dc,GR_WIDTH-1,64*HW_SCALE)==8) n++;
  }
  zoomHw=8;
  HwQueue(&game,54,HW_RAIN);
  HwUntil(&game,64);
  DrawHw(Fs,dc);
  if (HW_SCALE==2) {
    for(y=100;y<800;y+=2) for(x=0;x<1024;x+=2)
      if (GrPeek0(dc,x,y)!=GrPeek0(dc,x+1,y)) detail++;
  }
  MemCpy(&draft,&game,sizeof(HwWorld));
  toolHw=2; DrawHw(Fs,dc);
  if (PanelHw(550,170)!='b' || PanelHw(550,372)!=CH_ESC) return;
  "Framebuffer %dx%d, pitch %d, zoom checks %d, subpixel pairs %d\n",
    dc->width,dc->height,dc->width_internal,n,detail;
  if (n==3 && (HW_SCALE==1 || detail>100) &&
      GrPeek0(dc,GR_WIDTH-1,380*HW_SCALE)==1) "HOLYWORLD_TESTS_PASS\n";
  DCDel(dc);
}
DisplayHw;
ExitAiwnios;
