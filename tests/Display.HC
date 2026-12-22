#include "T:/Civ/src/World.HC"
#include "T:/Civ/src/Save.HC"
#include "T:/Civ/src/Scenario.HC"
#include "T:/Civ/src/View.HC"
Bool ArtChecksHw(CDC *dc) {
  I64 n=GR_WIDTH*GR_HEIGHT,i,z,p=52*128+48;
  U8 *last=MAlloc(n);
  U64 before;
  CDC *tree;
  Bool ok=TRUE;
  // Transparent corners must leave every underlying palette colour intact.
  for(i=0;i<9;i++) {
    tree=pineHw[i];
    FillHw(dc,0,0,40,64,i+1); GrBlot(dc,0,0,tree);
    if (GrPeek0(dc,0,0)!=i+1 || GrPeek0(dc,tree->width/2,0)!=10) ok=FALSE;
  }
  before=HwCheck(&game);
  for(z=4;z<=16;z*=2) {
    zoomHw=z;
    DrawHw(Fs,dc); MemCpy(last,dc->body,n);
    DrawHw(Fs,dc);
    if (MemCmp(last,dc->body,n)) ok=FALSE;
    cxHw=0; cyHw=127; DrawHw(Fs,dc);
    cxHw=64; cyHw=64; DrawHw(Fs,dc);
    if (MemCmp(last,dc->body,n)) ok=FALSE;
  }
  if (HwCheck(&game)!=before) ok=FALSE;
  zoomHw=8;
  DrawHw(Fs,dc); MemCpy(last,dc->body,n);
  // The world may advance between frames, never inside the drawing code.
  HwStep(&game); DrawHw(Fs,dc);
  if (!MemCmp(last,dc->body,n)) ok=FALSE;
  MemCpy(&draft,&game,sizeof(HwWorld));
  toolHw=2; draft.terrain[p]=0;
  DrawHw(Fs,dc); MemCpy(last,dc->body,n);
  draft.terrain[p]=1; DrawHw(Fs,dc);
  if (!MemCmp(last,dc->body,n)) ok=FALSE;
  draft.terrain[p]=0; DrawHw(Fs,dc);
  if (MemCmp(last,dc->body,n)) ok=FALSE;
  toolHw=0;
  Free(last);
  return ok;
}
U0 DisplayHw() {
  CDC *dc=DCNew(GR_WIDTH,GR_HEIGHT);
  I64 x,y,n=0,detail=0,z;
  if (PanelHw(550,356)!='e' || PanelHw(600,306)!='l') return;
  HwInit(&game);
  InitViewHw;
  for(z=4;z<=16;z*=2) {
    zoomHw=z;
    HwInit(&draft);
    if (!HwBrush(&draft,TileHw(XHw(8237),YHw(8237)),0,0) || draft.pos!=8237) return;
    DrawHw(Fs,dc);
    if (GrPeek0(dc,GR_WIDTH-1,64*HW_SCALE)==8) n++;
  }
  zoomHw=8;
  HwQueue(&game,54,HW_RAIN);
  HwUntil(&game,64);
  DrawHw(Fs,dc);
  if (HW_SCALE==2) {
    if (!ArtChecksHw(dc)) {"ART FAIL\n"; return;}
    "Sprites, pause, camera, animation, draft and world integrity OK\n";
    for(y=100;y<800;y+=2) for(x=0;x<1024;x+=2)
      if (GrPeek0(dc,x,y)!=GrPeek0(dc,x+1,y)) detail++;
  }
  MemCpy(&draft,&game,sizeof(HwWorld));
  toolHw=2; DrawHw(Fs,dc);
  if (PanelHw(540,268)!='[' || PanelHw(600,268)!=']') return;
  if (PanelHw(550,170)!='b' || PanelHw(550,372)!=CH_ESC) return;
  toolHw=0; historyHw=1;
  HwUntil(&game,144000);
  for(z=4;z<=16;z*=2) {
    zoomHw=z; FocusHw(game.camp[game.towns-1]);
    DrawHw(Fs,dc);
  }
  toolHw=2; DrawHw(Fs,dc);
  "Framebuffer %dx%d, pitch %d, zoom checks %d, subpixel pairs %d\n",
    dc->width,dc->height,dc->width_internal,n,detail;
  if (n==3 && (HW_SCALE==1 || detail>100) &&
      GrPeek0(dc,GR_WIDTH-1,380*HW_SCALE)==1) "HOLYWORLD_TESTS_PASS\n";
  DCDel(dc);
}
DisplayHw;
ExitAiwnios;
