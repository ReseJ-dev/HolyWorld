#include "T:/Civ/src/World.HC"
#include "T:/Civ/src/Save.HC"
#include "T:/Civ/src/Scenario.HC"
#include "T:/Civ/src/View.HC"
HwWorld a,b,played;
I64 errors=0;
U0 CheckHw(Bool ok,U8 *label) {
  if (!ok) {errors++; "FAIL %s\n",label;}
}
U0 TestHw() {
  I64 i;
  U8 *x="T:/Civ/tests/testA.sav",*y="T:/Civ/tests/testB.sav";
  HwInit(&a); HwQueue(&a,54,HW_RAIN);
  for(i=1;i<=156;i++) {
    HwStep(&a);
    CheckHw(a.grain[0]+a.grain[1]+a.load==44+a.harvest-a.food-a.seeds,"grain");
    CheckHw(a.wood[0]+a.wood[1]+a.logs==18+a.cut-a.built,"wood");
    if (i==65) {
      CheckHw(a.waiting && a.load==8 && a.pos%128==53,"wait with cargo");
      CheckHw(HwSlotIO(&a,TRUE,x,y),"save");
    }
  }
  CheckHw(a.delay==24 && a.arrived==112 && a.returned==152,"round trip");
  CheckHw(HwSlotIO(&b,FALSE,x,y) && b.tick==65,"load");
  HwUntil(&b,156);
  CheckHw(!MemCmp(&a,&b,sizeof(HwWorld)),"full state after load");
  HwInit(&a); a.closed=1;
  HwUntil(&a,180);
  CheckHw(!a.contact && !a.departed && HwNext(&a,a.pos,a.camp[1])<0,"isolation");
  HwInit(&a); a.closed=1; HwQueue(&a,60,HW_OPEN);
  HwUntil(&a,59); HwSlotIO(&a,TRUE,x,y); HwSlotIO(&b,FALSE,x,y);
  HwUntil(&a,140);
  for(i=0;i<10;i++) HwUntil(&b,b.tick+8);
  HwStep(&b);
  "contact %d rev %d\n",a.contact,a.revision;
  CheckHw(a.departed==84 && a.contact==124 && a.revision==1 && a.status[0]==1,"open once");
  CheckHw(!MemCmp(&a,&b,sizeof(HwWorld)),"schedule at 8x");
  HwInit(&a); a.grain[0]=0; HwUntil(&a,150);
  CheckHw(!a.harvest || !a.grain[0],"no seeds");
  CheckHw(!a.departed,"no phantom trade");
  HwInit(&a); a.families[0]=0; HwUntil(&a,150);
  CheckHw(!a.cart && !a.departed,"no workers");
  HwInit(&a); a.closed=1;
  MemCpy(&b,&a,sizeof(HwWorld));
  CheckHw(HwBrush(&b,8235,0,0) && b.pos==8235 && a.pos==8236,"copy");
  CheckHw(!HwBrush(&b,8235,1,0) && !HwBrush(&b,HW_FORD,2,0),"protected");
  CheckHw(HwBrush(&b,8234,1,0) && !HwPass(&b,8234),"water");
  CheckHw(HwBrush(&b,8234,2,0) && HwPass(&b,8234),"land");
  HwQueue(&a,80,HW_OPEN); HwQueue(&a,50,HW_RAIN); HwQueue(&a,50,HW_CLOSE);
  CheckHw(HwPending(&a)==1 && HwPending(&a,1)==2,"stable order");
  CheckHw(HwChange(&a,1,0) && !HwChange(&a,1,60),"cancel");
  CheckHw(HwChange(&a,0,60) && !HwChange(&a,0,-1),"reschedule");
  HwUntil(&a,60);
  CheckHw(!a.closed && !a.wet && !HwChange(&a,0,0) && HwPending(&a)==-1,"single execution");
  CheckHw(!HwBrush(&a,8234,1,0) && !HwScenario(&a,TRUE),"immutable start");
  // Only test slots are damaged. The previous generation must survive.
  FileWrite(x,"bad",3); FileWrite(y,"bad",3);
  HwInit(&a); HwUntil(&a,10); HwSlotIO(&a,TRUE,x,y);
  HwUntil(&a,20); HwSlotIO(&a,TRUE,x,y);
  FileWrite(y,"bad",3);
  CheckHw(HwSlotIO(&b,FALSE,x,y) && b.tick==10,"truncated slot");
  a.version=999;
  CheckHw(!HwSlotIO(&a,TRUE,x,y),"reject unknown version");
  CheckHw(HwSlotIO(&b,FALSE,x,y) && b.tick==10,"recover prior version");
  HwInit(&a);
  HwQueue(&a,10,HW_OPEN); HwQueue(&a,10,HW_CLOSE);
  HwUntil(&a,11);
  CheckHw(a.closed && a.revision==1,"same tick order");
  HwInit(&a); a.closed=1;
  HwQueue(&a,30,HW_OPEN); a.reserve[0]=1000;
  HwUntil(&a,200);
  CheckHw(!a.closed && !a.contact && !a.departed,"open without demand");
  HwInit(&a); HwQueue(&a,54,HW_RAIN);
  HwUntil(&a,30); MemCpy(&b,&a,sizeof(HwWorld));
  HwUntil(&a,42); HwQueue(&a,120,HW_CLOSE);
  HwUntil(&a,125); HwQueue(&a,135,HW_OPEN);
  HwUntil(&a,180);
  CheckHw(HwReplayFrom(&b,&a,&played),"start replay");
  HwUntil(&played,180);
  CheckHw(!MemCmp(&a,&played,sizeof(HwWorld)),"replay live interventions");
  HwInit(&game); MemCpy(&draft,&game,sizeof(HwWorld));
  toolHw=2; EditKeyHw('b'); EditKeyHw('o'); EditKeyHw(']');
  CheckHw(draft.closed && draft.due[0]==61 && !game.closed && !game.count,"draft isolated");
  EditKeyHw(CH_ESC);
  CheckHw(!toolHw && !game.closed && !game.count,"discard draft");
  toolHw=2; EditKeyHw('e');
  CheckHw(game.closed && game.count==1 && originHw.due[0]==61,"apply draft");
  HwInit(&game); game.choices=4;
  AdvanceHw(180);
  CheckHw(game.oracle==3 && game.count==1 && game.delay==24,"oracle rain");
  CheckHw(HwReplayFrom(&originHw,&game,&played),"oracle replay");
  HwUntil(&played,180);
  CheckHw(!MemCmp(&game,&played,sizeof(HwWorld)),"same oracle result");
  HwInit(&game); game.choices=8;
  AdvanceHw(1440);
  CheckHw(game.grain[0]==0 && game.oracle==4,"blight");
  HwInit(&game); game.choices=18;
  AdvanceHw(180);
  CheckHw(game.oracle==2 || game.oracle==5,"only selected options");
  HwInit(&game); stopHw=67; AdvanceHw(180);
  CheckHw(game.tick==67,"batch stops on replay tick"); stopHw=-1;
  HwInit(&game); followHw=0; AdvanceHw(30*1440);
  CheckHw(cxHw+128*cyHw==game.camp[game.home[0]],"camera follows family");
  historyHw=1;
  for(i=game.stories-1;i>=0;i--) if (game.who[i]==0) break;
  CheckHw(i>=0,"family history");
  if (i>=0) {
    offsetHw=game.stories-1-i; JumpHw(0);
    CheckHw(cxHw+128*cyHw==game.site[i] && followHw<0,"historical location");
    JumpHw(0,TRUE); CheckHw(followHw==0,"follow by click");
  }
  "Checked economy, isolation, snapshots, replay and editor. Errors: %d\n",errors;
  if (!errors) "HOLYWORLD_TESTS_PASS\n";
}
TestHw;
ExitAiwnios;
