#include "T:/Civ/src/World.HC"
#include "T:/Civ/src/Save.HC"
#include "T:/Civ/src/Scenario.HC"
HwWorld a,b,gameCentury;
U0 CenturyHw() {
  I64 i,j,n,c=0,g=0,l=0,f=0,trees=0;
  U8 *x="T:/Civ/tests/CenturyA.sav",*y="T:/Civ/tests/CenturyB.sav";
  HwInit(&a);
  for(i=0;i<HW_N;i++) if (a.terrain[i]==2) trees+=16;
  for(i=1;i<=100;i++) {
    HwUntil(&a,i*1440);
    if (!(i%10)) "Year %d towns %d households %d migrations %d logs cut %d\n",i,a.towns,a.houses,a.moves,a.cut;
    if (i==50 && (!HwSlotIO(&a,TRUE,x,y) || !HwSlotIO(&b,FALSE,x,y))) return;
  }
  HwUntil(&b,144000);
  if (MemCmp(&a,&b,sizeof(HwWorld))) return;
  for(i=0;i<a.towns;i++) {
    n=0;
    for(j=0;j<a.houses;j++) if (a.home[j]==i) n++;
    if (a.families[i]!=n || a.wood[i]<0 || a.grain[i]<0) return;
    f+=n; c+=a.city[i]; g+=a.grain[i]; l+=a.wood[i];
  }
  for(i=0;i<HW_N;i++) trees-=a.timber[i];
  "Cities %d stories %d grain %d wood %d\n",c,a.stories,g,l;
  if (!c || trees+a.regrown!=a.cut || f!=a.houses || g+a.load!=44+a.harvest-a.food-a.seeds-a.spoiled ||
      l+a.logs!=18+a.cut-a.built-a.fuel) return;
  for(i=0;i<a.stories && i<HW_HISTORY;i++)
    "Y%d event %d family %d from %d at %d,%d\n",a.date[i]/1440,a.story[i],a.who[i]+1,a.source[i]+1,a.site[i]%128,a.site[i]/128;
  // Controlled comparison: isolate each allowed intervention.
  for(i=0;i<=5;i++) {
    HwInit(&gameCentury); gameCentury.choices=0;
    if (i) gameCentury.choices=1<<(i-1);
    if (!HwOracle(&gameCentury) || gameCentury.oracle!=i) return;
    HwUntil(&gameCentury,144000);
    if (!i && MemCmp(&a,&gameCentury,sizeof(HwWorld))) return;
    c=0;
    for(j=0;j<gameCentury.towns;j++) c+=gameCentury.city[j];
    "Choice %d contact %d towns %d cities %d homes %d migrations %d\n",i,gameCentury.contact,gameCentury.towns,c,gameCentury.houses,gameCentury.moves;
  }
  if (a.moves && a.towns>2 && a.stories<=HW_HISTORY) "HOLYWORLD_TESTS_PASS\n";
}
CenturyHw;
ExitAiwnios;
