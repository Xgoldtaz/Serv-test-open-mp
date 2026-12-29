#include <a_samp>

// Commissariat de Los Santos amenage : portes automatiques, ascenseur, cellules.
// Placer les fichiers lspd*.dff et lspd.txd dans le dossier models/.

#define FIRST_LSPD     (-20000)   // 31 numeros decroissants, jusqu'a -20030
#define BASE_SOLID     19059
#define BASE_GLASS     19605
#define DIALOG_LIFT    20500
#define TELEPORT_CMD   1          // 0 = desactive la commande /lspd
#define INFO           0xBCE7FFFF

#define TEXTURES_JEU   1          // textures de GTA sur les meubles sur mesure (0 = textures du pack)
#define FILES          43
#define BODY           17
#define MODEL_CAR      17
#define MODEL_LANDING  18
#define MODEL_DOOR     19
#define MODEL_PANE     20
#define MODEL_CELL     21
#define MODEL_LEAF     22         // puis bois, metal, metal large, double, petit double
#define MODEL_ROOF     27
#define MODEL_SAS      28
#define MODEL_YARD     30
#define MODEL_CAR2     31
#define MODEL_GATE     32
#define MODEL_ROOF2    33         // parties peintes ou metalliques : couleurs calculees
#define MODEL_YARD2    34
#define MODEL_MIRROR   35         // pieces inversees, derriere les miroirs
#define MODEL_HIDE     39         // meubles masques a celui qui se regarde
#define MODEL_GLOW     29         // lumiere volumetrique de l'abri du toit (visible la nuit)
#define VEHICULES      1          // voitures de police et fourriere du parking (0 = aucune)
#define DOOR_RANGE     2.0
#define MAX_NEAR       300        // meubles charges en meme temps pour un joueur
#define NEAR_STEP      40         // meubles crees par passage
#define NEAR_IN        24.0       // rayon de chargement dans les etages
#define NEAR_PARK      42.0       // rayon de chargement au parking et sur le toit
#define FLOORS         5          // 0 rez-de-chaussee, 1 et 2 etages, 3 sous-sol, 4 = etage 3 (sas)
#define CELLS          4
#define LIFT_X         1574.30
#define LIFT_Y         (-1675.60)
#define DOOR_X         1555.95
#define DOOR_Z         15.20
#define SHAFT_X        1573.08
// Etage 3 au pied de la tour, heliport sur une plateforme au-dessus : les deux cabines montent vraiment,
// dans une gaine continue, comme entre les autres etages.
#define SAS_Z          27.5
#define ROOF_Z         31.7
#define TOP_X          1564.90    // second ascenseur : etage 3 vers plateforme
#define TOP_Y          (-1682.50)
#define GATE_X         1546.27    // grille du parking exterieur, ouverte a l'approche
#define GATE_Y         (-1628.10)
#define GATE_CAR       16.0       // distance d'ouverture en vehicule
#define GATE_FOOT      6.0        // distance d'ouverture a pied
#define GATE_SLIDE     3.80
#define FISH           10

new const Files[FILES][] =
{
    "lspd_ext.dff","lspd_fen.dff","lspd_cour.dff","lspd_vitres.dff","lspd_park.dff",
    "lspd_n0.dff","lspd_n1.dff","lspd_n2.dff","lspd_n3.dff",
    "lspd_m0a.dff","lspd_m0b.dff","lspd_m1a.dff","lspd_m1b.dff","lspd_m2a.dff","lspd_m2b.dff","lspd_m3a.dff","lspd_m3b.dff",
    "lspd_cabine.dff","lspd_palier.dff","lspd_porte.dff","lspd_portev.dff","lspd_grille.dff",
    "lspd_p1.dff","lspd_p2.dff","lspd_p3.dff","lspd_p4.dff","lspd_p5.dff","lspd_toit.dff","lspd_sas.dff","lspd_lueur.dff","lspd_parvis.dff","lspd_cabine2.dff","lspd_portail.dff","lspd_toit2.dff","lspd_parvis2.dff",
    "lspd_reflet0.dff","lspd_reflet1.dff","lspd_reflet2.dff","lspd_reflet3.dff","lspd_cache0.dff","lspd_cache1.dff","lspd_cache2.dff","lspd_cache3.dff"
};
new Txd[] = "lspd.txd";
new const Float:Fixed[BODY][4] =    // x, y, z, distance d'affichage
{
    {1571.6016,-1675.7500,35.6797,450.0},
    {1571.6016,-1675.7500,35.6797,300.0},
    {1578.5000,-1676.4000,12.5000,400.0},
    {1571.6016,-1675.7500,35.6797,300.0},
    {1568.3000,-1677.8000,8.4000,300.0},
    {1565.0000,-1675.7500,15.2000,250.0},
    {1565.0000,-1675.7500,18.3000,250.0},
    {1565.0000,-1675.7500,22.4000,250.0},
    {1565.0000,-1675.7500,5.2000,250.0},
    {1565.0000,-1675.7500,15.2000,120.0},
    {1565.0000,-1675.7500,15.2000,120.0},
    {1565.0000,-1675.7500,18.3000,120.0},
    {1565.0000,-1675.7500,18.3000,120.0},
    {1565.0000,-1675.7500,22.4000,120.0},
    {1565.0000,-1675.7500,22.4000,120.0},
    {1565.0000,-1675.7500,5.2000,120.0},
    {1565.0000,-1675.7500,5.2000,120.0}
};
new const Float:FloorZ[FLOORS] = {15.2,18.3,22.4,5.2,27.5};
new const LiftMenu[FLOORS] = {4,2,1,0,3};
#include "lspd_meubles.inc"
new const Float:GatePos[2][4] =   // vantaux de la grille : x, y, z, angle
{
    {1546.2700,-1628.1000,12.4400,0.0},
    {1546.2700,-1628.1000,12.4400,180.0}
};
new const Float:Cell[CELLS][2] =
{
    {1546.7800,-1706.9400},
    {1549.4800,-1706.9400},
    {1552.1800,-1706.9400},
    {1554.8800,-1706.9400}
};
new body[BODY], leaf[2], pane[2], landing[FLOORS][2], cabin, glow, yard, yard2, roof2, outside[sizeof OutObjects], topDoor[2][2], topCab, gate[sizeof GatePos], gateOpen, roof, sas, fish[FISH], fishDir[FISH], Float:fishY[FISH], Float:fishZ[FISH], cell[CELLS];
new doorLeaf[sizeof Doors][2], bool:doorOpen[sizeof Doors];
new near_[MAX_PLAYERS][MAX_NEAR]; // meuble+1 dans les 16 bits hauts, objet joueur dans les 16 bits bas
new nearCount[MAX_PLAYERS], nearTurn;
#if VEHICULES
new parked[sizeof Cars];
#endif
new Text3D:label[FLOORS+CELLS+2];
new cellOpen[CELLS], cellHold[CELLS], entryOpen, liftFloor, liftTarget, liftMoving, topAt, topMoving, ready, entryTimer, liftTimer, topTimer;
// Miroirs. Le mur est ouvert derriere la glace : on y voit la piece inversee (modele calcule), ses objets
// inverses et un acteur qui recopie le joueur. Le tout est cree pour celui qui est dans la piece.
#define TWIN_TIME      50         // creation et retrait du double, en ms ; il suit ensuite chaque paquet du joueur
#define TWIN_RANGE     6.0        // distance au miroir a partir de laquelle le double apparait
#define TWIN_GAP       0.60       // le double reste toujours a cette distance derriere la glace
#define TWIN_LEAD      0          // avance fixe en ms, ajoutee au ping pour compenser le retard
#define TWIN_LEAD_MAX  220        // avance totale maximale, en ms
#define TWIN_AHEAD     0.50       // le double n'est jamais avance de plus que cette distance, en metres
#define TWIN_MODE      1          // mode de depart : 0 avec anticipation du ping, 1 sans anticipation, 2 sans mouvement des jambes
#define TWIN_QUIET     90         // sans paquet depuis ce delai (ms), le joueur est considere a l'arret
#define TWIN_NEAR      1.30       // plus pres que ca de la glace, le double marche au lieu de courir
new mirSet[MAX_PLAYERS], mirRoom[MAX_PLAYERS], mirObj[MAX_PLAYERS][MIR_MAX], mirDoor[MAX_PLAYERS][MIR_DOORS][2], mirHide[MAX_PLAYERS][MIRRORS];
new twin[MAX_PLAYERS], twinMove[MAX_PLAYERS], twinWant[MAX_PLAYERS], twinSame[MAX_PLAYERS], twinTick[MAX_PLAYERS], twinHold[MAX_PLAYERS], twinMode[MAX_PLAYERS], Float:twinFast[MAX_PLAYERS], bool:twinAnim[MAX_PLAYERS], Float:twinPos[MAX_PLAYERS][3], Float:twinAng[MAX_PLAYERS], Float:twinSeen[MAX_PLAYERS], mirCount, mirTimer;
new txtMirror[]="MirrorTick", txtEntry[]="EntryTick", txtLift[]="LiftGo", txtTop[]="TopGo", txtInt[]="i";
forward EntryTick();
forward MirrorTick();
forward LiftGo(stage);
forward TopGo(stage);
forward BaladeLspdStatus();
public BaladeLspdStatus() return ready ? 1 : 2;

stock RemoveLspd(playerid)
{
    RemoveBuildingForPlayer(playerid, 3976, 1571.6016, -1675.7500, 35.6797, 0.25);
    RemoveBuildingForPlayer(playerid, 3975, 1578.4688, -1676.4219, 13.0703, 0.25);
    RemoveBuildingForPlayer(playerid, 4064, 1571.6016, -1675.7500, 35.6797, 0.25);
    RemoveBuildingForPlayer(playerid, 4063, 1578.4688, -1676.4219, 13.0703, 0.25);
    RemoveBuildingForPlayer(playerid, 4032, 1568.2891, -1677.7813, 10.8203, 1.00); // parking souterrain, refait a l'identique
    RemoveBuildingForPlayer(playerid, 4232, 1568.2891, -1677.7813, 10.8203, 1.00);
    RemoveBuildingForPlayer(playerid, 4228, 1568.2891, -1677.7813, 10.8203, 60.00); // sa version lointaine
    RemoveBuildingForPlayer(playerid, 1536, 1555.9063, -1675.6000, 15.2000, 3.00); // deux portes fixes de l'entree
}
#if TEXTURES_JEU
stock SkinLspd(objectid,slot,wood)
{
    if(wood) SetObjectMaterial(objectid,slot,1730,"cj_furniture","CJ_WOOD5",0);
    else SetObjectMaterial(objectid,slot,1736,"cj_ammo","CJ_Black_metal",0);
}
#endif
stock MoveEntry(open)
{
    entryOpen=open;
    for(new i=0;i<2;i++)
    {
        new Float:y=LIFT_Y+(i?1.0:-1.0)*(open?2.05:0.75);
        MoveObject(leaf[i],DOOR_X,y,DOOR_Z,2.6);
        MoveObject(pane[i],DOOR_X,y,DOOR_Z,2.6);
    }
}
// Doors : etage, type, axe du mur (1 = le long de X), ligne, centre, sens, 2 vantaux
stock LeafPos(d,i,bool:open,&Float:x,&Float:y)
{
    new Float:w=LeafWidth[Doors[d][1]], Float:p=DoorPos[d][1];
    if(Doors[d][3]) p+=(i?1.0:-1.0)*w*(open?1.50:0.50);
    else if(open) p+=float(Doors[d][2+2])*(w+0.02);
    if(Doors[d][2]) { x=p; y=DoorPos[d][0]; }
    else { x=DoorPos[d][0]; y=p; }
}
stock MoveDoor(d,bool:open)
{
    new Float:x,Float:y;
    doorOpen[d]=open;
    for(new i=0;i<=Doors[d][3];i++)
    {
        LeafPos(d,i,open,x,y);
        MoveObject(doorLeaf[d][i],x,y,FloorZ[Doors[d][0]],2.4);
    }
    if(mirCount) for(new p=0;p<MAX_PLAYERS;p++) if(mirSet[p]) for(new q=0;q<MIR_DOORS;q++) if(MirDoors[mirSet[p]-1][q]==d) MirrorDoor(p,q,true);
}
stock MoveCell(c,open)
{
    cellOpen[c]=open;
    MoveObject(cell[c],Cell[c][0]+(open?1.12:0.0),Cell[c][1],DOOR_Z,1.8);
}
stock LandingPos(floor,i,open,&Float:x,&Float:y)
{
    new Float:d=(i?1.0:-1.0)*(open?0.88:0.30);
    #pragma unused floor
    x=SHAFT_X; y=LIFT_Y+d;
}
stock MoveLanding(floor,open)
{
    new Float:x,Float:y;
    for(new i=0;i<2;i++)
    {
        LandingPos(floor,i,open,x,y);
        MoveObject(landing[floor][i],x,y,FloorZ[floor],0.9);
    }
}
// end : 0 = etage 3 (porte cote salle), 1 = plateforme (porte cote heliport)
stock MoveTopDoor(end,open)
{
    for(new i=0;i<2;i++) MoveObject(topDoor[end][i],TOP_X+(i?1.0:-1.0)*(open?0.88:0.30),TOP_Y+(end?-1.22:1.22),end?ROOF_Z:SAS_Z,0.9);
}
stock MoveGate(open)
{
    gateOpen=open;
    for(new i=0;i<sizeof GatePos;i++) MoveObject(gate[i],GatePos[i][0],GatePos[i][1]+(open?(i?-GATE_SLIDE:GATE_SLIDE):0.0),GatePos[i][2],2.4);
}
stock CallLift(target)
{
    if(liftMoving) return 0;
    if(target==liftFloor) { MoveLanding(target,1); return 1; }
    MoveLanding(liftFloor,0);
    liftTarget=target;
    liftMoving=1;
    liftTimer=SetTimerEx(txtLift,900,false,txtInt,0);
    return 1;
}
// portes fermees : la cabine part, avec ses passagers
public LiftGo(stage)
{
    #pragma unused stage
    liftTimer=0;
    MoveObject(cabin,LIFT_X,LIFT_Y,FloorZ[liftTarget],2.2);
    return 1;
}
stock CallTop(end)
{
    if(topMoving) return 0;
    if(end==topAt) { MoveTopDoor(end,1); return 1; }
    MoveTopDoor(topAt,0);
    topMoving=1;
    topTimer=SetTimerEx(txtTop,900,false,txtInt,0);
    return 1;
}
public TopGo(stage)
{
    #pragma unused stage
    topTimer=0;
    MoveObject(topCab,TOP_X,TOP_Y,topAt ? SAS_Z : ROOF_Z,2.2);
    return 1;
}
// va-et-vient dans la partie centrale du bac ; la position est recalee a chaque demi-tour
stock SwimFish(k,first)
{
    new Float:x=1559.05+0.035*float(k), Float:t=0.8+0.05*float(random(11));
    if(first) fishY[k]=-1677.1+0.24*float(k-5), fishZ[k]=28.80+0.06*float((k*7)%10), fishDir[k]=k&1;
    SetObjectPos(fish[k],x,fishY[k],fishZ[k]);
    fishDir[k]=1-fishDir[k];
    SetObjectRot(fish[k],0.0,0.0,fishDir[k] ? 0.0 : 180.0);
    fishY[k]=-1677.1+(fishDir[k] ? t : -t);
    fishZ[k]=28.75+0.05*float(random(14));
    MoveObject(fish[k],x,fishY[k],fishZ[k],0.14+0.02*float(random(9)));
}
public OnObjectMoved(objectid)
{
    if(!ready) return 1;
    if(objectid==cabin) { if(liftMoving) { liftMoving=0; liftFloor=liftTarget; MoveLanding(liftFloor,1); } }
    else if(objectid==topCab) { if(topMoving) { topMoving=0; topAt=1-topAt; MoveTopDoor(topAt,1); } }
    else for(new k=0;k<FISH;k++) if(objectid==fish[k]) { SwimFish(k,0); break; }
    return 1;
}
stock bool:InMir(const Float:b[6],Float:x,Float:y,Float:z) return (x>b[0] && x<b[1] && y>b[2] && y<b[3] && z>b[4] && z<b[5]);
stock Reflect(k,&Float:x,&Float:y)
{
    if(MirAxis[k]) y=2.0*MirPlane[k]-y;
    else x=2.0*MirPlane[k]-x;
}
stock MirrorDoor(playerid,q,bool:move)
{
    new k=mirSet[playerid]-1, d=MirDoors[k][q], Float:x, Float:y, Float:a;
    for(new i=0;i<=Doors[d][3];i++)
    {
        LeafPos(d,i,doorOpen[d],x,y);
        Reflect(k,x,y);
        if(move) { if(mirDoor[playerid][q][i]) MovePlayerObject(playerid,mirDoor[playerid][q][i],x,y,FloorZ[Doors[d][0]]+0.012,2.4); continue; }
        a=(Doors[d][2]?0.0:90.0)+(((Doors[d][3] && i) || (!Doors[d][3] && Doors[d][4]>0)) ? 180.0 : 0.0);
        a=MirAxis[k] ? (0.0-a) : (180.0-a);
        mirDoor[playerid][q][i]=CreatePlayerObject(playerid,FIRST_LSPD-MODEL_LEAF-Doors[d][1],x,y,FloorZ[Doors[d][0]]+0.012,0.0,0.0,a,60.0);
    }
}
stock TwinOff(playerid)
{
    if(twin[playerid]) { DestroyActor(twin[playerid]-1); twin[playerid]=0; }
}
stock MirrorOff(playerid)
{
    TwinOff(playerid);
    if(!mirSet[playerid]) return;
    if(mirRoom[playerid]) DestroyPlayerObject(playerid,mirRoom[playerid]);
    for(new i=0;i<MIR_MAX;i++) if(mirObj[playerid][i]) { DestroyPlayerObject(playerid,mirObj[playerid][i]); mirObj[playerid][i]=0; }
    for(new q=0;q<MIR_DOORS;q++) for(new i=0;i<2;i++) if(mirDoor[playerid][q][i]) { DestroyPlayerObject(playerid,mirDoor[playerid][q][i]); mirDoor[playerid][q][i]=0; }
    mirRoom[playerid]=0; mirSet[playerid]=0; mirCount--;
}
stock MirrorOn(playerid,k)
{
    mirSet[playerid]=k+1; mirCount++;
    mirRoom[playerid]=CreatePlayerObject(playerid,FIRST_LSPD-MODEL_MIRROR-k,MirPivot[k][0],MirPivot[k][1],MirPivot[k][2],0.0,0.0,0.0,60.0);
    for(new i=MirStart[k],n=0;i<MirStart[k+1] && n<MIR_MAX;i++,n++) mirObj[playerid][n]=CreatePlayerObject(playerid,MirObjects[i],MirPos[i][0],MirPos[i][1],MirPos[i][2],0.0,0.0,MirPos[i][3],60.0);
    for(new q=0;q<MIR_DOORS;q++) if(MirDoors[k][q]>=0) MirrorDoor(playerid,q,false);
}
// zone de vue d'un miroir, et meubles de la piece voisine a masquer
stock MirrorZone(playerid,Float:x,Float:y,Float:z)
{
    new want;
    for(new k=0;k<MIRRORS;k++) if(InMir(MirView[k],x,y,z)) { want=k+1; break; }
    if(want!=mirSet[playerid])
    {
        MirrorOff(playerid);
        if(want) MirrorOn(playerid,want-1);
    }
    for(new k=0;k<MIRRORS;k++)
    {
        if(!MirHidden[k]) continue;
        new bool:see=(want!=k+1 && floatabs(x-MirPivot[k][0])<45.0 && floatabs(y-MirPivot[k][1])<45.0 && z>10.0 && z<40.0);
        if(see==(mirHide[playerid][k]!=0)) continue;
        if(see) mirHide[playerid][k]=CreatePlayerObject(playerid,FIRST_LSPD-MODEL_HIDE-k,MirPivot[k][0],MirPivot[k][1],MirPivot[k][2],0.0,0.0,0.0,80.0);
        else { DestroyPlayerObject(playerid,mirHide[playerid][k]); mirHide[playerid][k]=0; }
    }
}
stock MirrorReset(playerid,bool:remove)
{
    if(remove)
    {
        MirrorOff(playerid);
        for(new k=0;k<MIRRORS;k++) if(mirHide[playerid][k]) DestroyPlayerObject(playerid,mirHide[playerid][k]);
    }
    else
    {
        TwinOff(playerid);
        if(mirSet[playerid]) mirCount--;
        mirSet[playerid]=0; mirRoom[playerid]=0;
        for(new i=0;i<MIR_MAX;i++) mirObj[playerid][i]=0;
        for(new q=0;q<MIR_DOORS;q++) mirDoor[playerid][q][0]=mirDoor[playerid][q][1]=0;
    }
    for(new k=0;k<MIRRORS;k++) mirHide[playerid][k]=0;
}
stock Float:Limit(Float:v,Float:a,Float:b) return (v<a) ? a : ((v>b) ? b : v);
// Place et angle du double. Le joueur est anticipe d'apres sa vitesse et son ping, car sa position arrive en
// retard au serveur puis repart vers son ecran. Le resultat ne peut jamais franchir la glace ni les murs.
stock TwinAim(playerid,k,bool:moving,&Float:x,&Float:y,&Float:z,&Float:a,&Float:speed)
{
    new Float:vx,Float:vy,Float:vz,Float:turn, keys, ud, lr, Float:room, Float:push, lead=GetPlayerPing(playerid)+TWIN_LEAD, now=GetTickCount(), Float:s;
    if(lead>TWIN_LEAD_MAX) lead=TWIN_LEAD_MAX;
    s=float(lead)*0.001;
    GetPlayerPos(playerid,x,y,z);
    GetPlayerFacingAngle(playerid,a);
    GetPlayerVelocity(playerid,vx,vy,vz);
    vx*=50.0; vy*=50.0; // metres par seconde
    speed=floatsqroot(vx*vx+vy*vy);
    // touches relachees : arret immediat, sans attendre que la vitesse retombe
    GetPlayerKeys(playerid,keys,ud,lr);
    if(!ud && !lr) moving=false;
    if(!moving) speed=0.0;
    // aucune avance a l'arret ou pendant un freinage ; vers la glace, jamais plus du tiers de ce qui reste
    if(moving && !twinMode[playerid] && speed>twinFast[playerid]*0.8)
    {
        if(speed*s>TWIN_AHEAD) s=TWIN_AHEAD/speed;
        vx*=s; vy*=s;
        room=(MirPlane[k]-(MirAxis[k]?y:x)-TWIN_GAP)*0.333;
        if(room<0.0) room=0.0;
        push=MirAxis[k]?vy:vx;
        if(push>room) { if(MirAxis[k]) vy=room; else vx=room; }
        x+=vx; y+=vy;
    }
    twinFast[playerid]=speed;
    // rotation : meme anticipation, limitee
    turn=a-twinSeen[playerid];
    if(turn>180.0) turn-=360.0; else if(turn<-180.0) turn+=360.0;
    if(moving && !twinMode[playerid] && now>twinTick[playerid] && now-twinTick[playerid]<200) turn=Limit(turn*float(lead)/float(now-twinTick[playerid]),-35.0,35.0); else turn=0.0;
    twinSeen[playerid]=a;
    a+=turn*0.6;
    Reflect(k,x,y);
    a=MirAxis[k] ? (180.0-a) : (0.0-a);
    while(a<0.0) a+=360.0;
    while(a>=360.0) a-=360.0;
    // la piece inversee est toujours du cote positif du miroir
    if(MirAxis[k]) { y=Limit(y,MirPlane[k]+TWIN_GAP,MirBox[k][3]-0.4); x=Limit(x,MirBox[k][0]+0.4,MirBox[k][1]-0.4); }
    else { x=Limit(x,MirPlane[k]+TWIN_GAP,MirBox[k][1]-0.4); y=Limit(y,MirBox[k][2]+0.4,MirBox[k][3]-0.4); }
}
stock TwinFollow(playerid,bool:moving)
{
    new Float:x,Float:y,Float:z,Float:a,Float:speed, mode, k=mirSet[playerid]-1, id=twin[playerid]-1;
    TwinAim(playerid,k,moving,x,y,z,a,speed);
    // lockx et locky a 1 : l'avancee contenue dans l'animation deplace vraiment l'acteur, donc chaque SetActorPos
    // l'annule. A 0 elle s'ajoutait a l'image sans que le serveur puisse la corriger (decalage de 2 m).
    mode=(speed>6.3) ? 3 : ((speed>3.0) ? 2 : ((speed>0.4) ? 1 : 0));
    if(mode>1 && (MirAxis[k]?y:x)-MirPlane[k]<TWIN_NEAR) mode=1;
    if(twinMode[playerid]==2) mode=0; // mode 2 : aucun mouvement de jambes
    // l'arret est immediat ; seul un changement d'allure attend une confirmation
    if(mode==twinWant[playerid]) twinSame[playerid]++; else { twinWant[playerid]=mode; twinSame[playerid]=0; }
    if(mode!=twinMove[playerid] && (!mode || twinSame[playerid]>0))
    {
        twinMove[playerid]=mode;
        if(mode==3) ApplyActorAnimation(id,"GYMNASIUM","gym_tread_sprint",4.1,1,1,1,0,0);
        else if(mode==2) ApplyActorAnimation(id,"GYMNASIUM","gym_tread_jog",4.1,1,1,1,0,0);
        else if(mode==1) ApplyActorAnimation(id,"GYMNASIUM","gym_tread_walk",4.1,1,1,1,0,0);
        else { ApplyActorAnimation(id,"PED","IDLE_STANCE",16.0,1,0,0,0,0); twinHold[playerid]=10; } // remplace la course au lieu de la laisser finir
    }
    // apres un arret, la position est renvoyee pendant une demi-seconde pour annuler tout glissement
    if(twinHold[playerid]>0 || floatabs(x-twinPos[playerid][0])>0.01 || floatabs(y-twinPos[playerid][1])>0.01 || floatabs(z-twinPos[playerid][2])>0.02)
    {
        if(twinHold[playerid]>0) twinHold[playerid]--;
        SetActorPos(id,x,y,z);
        twinPos[playerid][0]=x; twinPos[playerid][1]=y; twinPos[playerid][2]=z;
    }
    if(floatabs(a-twinAng[playerid])>1.5) { SetActorFacingAngle(id,a); twinAng[playerid]=a; }
    return 1;
}
public OnPlayerUpdate(playerid)
{
    if(twin[playerid] && mirSet[playerid])
    {
        TwinFollow(playerid,true);
        twinTick[playerid]=GetTickCount();
    }
    return 1;
}
// creation et retrait du double
public MirrorTick()
{
    if(!mirCount) return 1;
    new bool:busy[MIRRORS], Float:x, Float:y, Float:z, Float:a, Float:v, Float:d;
    for(new i=0;i<MAX_PLAYERS;i++) if(IsPlayerConnected(i))
    {
        GetPlayerPos(i,x,y,z);
        for(new k=0;k<MIRRORS;k++) if(InMir(MirBox[k],x,y,z)) busy[k]=true; // quelqu'un est vraiment dans la piece voisine
    }
    for(new i=0;i<MAX_PLAYERS;i++)
    {
        if(!mirSet[i] || !IsPlayerConnected(i)) continue;
        new k=mirSet[i]-1;
        GetPlayerPos(i,x,y,z);
        d=MirPlane[k]-(MirAxis[k]?y:x);
        Reflect(k,x,y);
        if(busy[k] || d<0.0 || d>TWIN_RANGE || GetPlayerState(i)!=PLAYER_STATE_ONFOOT || !InMir(MirBox[k],x,y,z)) { TwinOff(i); continue; }
        if(twin[i])
        {
            // un joueur immobile n'envoie presque plus de paquets : c'est ici que le double s'arrete
            if((twinMove[i] || twinHold[i]>0) && GetTickCount()-twinTick[i]>TWIN_QUIET) TwinFollow(i,false);
            continue;
        }
        if(!twinAnim[i]) { twinAnim[i]=true; ApplyAnimation(i,"GYMNASIUM","null",0.0,0,0,0,0,0); } // charge les animations chez lui
        new skin=GetPlayerCustomSkin(i);
        if(skin<=0) skin=GetPlayerSkin(i);
        twinSeen[i]=0.0; twinTick[i]=GetTickCount(); twinFast[i]=0.0; twinHold[i]=0;
        TwinAim(i,k,false,x,y,z,a,v);
        new id=CreateActor(skin,x,y,z,a);
        if(id==INVALID_ACTOR_ID || id<0) continue;
        SetActorInvulnerable(id,true);
        twin[i]=id+1; twinMove[i]=0; twinWant[i]=0; twinSame[i]=0;
        twinPos[i][0]=x; twinPos[i][1]=y; twinPos[i][2]=z; twinAng[i]=a;
    }
    return 1;
}
// Mobilier : cree pour chaque joueur, a son niveau et autour de lui seulement.
// Le client et le serveur plafonnent a 1000 objets : tout charger d'un coup fait planter le jeu.
stock PropFloor(Float:x,Float:y,Float:z)
{
    if(x<1505.0 || x>1630.0 || y<-1740.0 || y>-1615.0 || z>70.0 || z<2.0) return -1;
    if(z>26.6 && z<31.2 && y>-1683.9 && y<-1667.3 && x>1557.7 && (x<1571.5 || (x<1576.0 && y>-1677.0 && y<-1674.2))) return 4;
    return z<12.4 ? 3 : (z<18.2 ? 0 : (z<22.2 ? 1 : (z<26.6 ? 2 : 5)));
}
stock PropsClear(playerid)
{
    for(new s=0;s<MAX_NEAR && nearCount[playerid]>0;s++) if(near_[playerid][s])
    {
        DestroyPlayerObject(playerid,near_[playerid][s]&0xFFFF);
        near_[playerid][s]=0;
        nearCount[playerid]--;
    }
    nearCount[playerid]=0;
}
stock PropsNear(playerid,Float:x,Float:y,Float:z)
{
    new floor=PropFloor(x,y,z);
    if(floor<0) { if(nearCount[playerid]) PropsClear(playerid); return 1; }
    new bool:have[MAX_FLOOR], first=FloorStart[floor], last=FloorStart[floor+1], k, o, slot, left=NEAR_STEP;
    new Float:range=(floor==3 || floor==5)?NEAR_PARK:NEAR_IN, Float:far=(range+5.0)*(range+5.0), Float:a, Float:b, Float:lim;
    for(new s=0;s<MAX_NEAR;s++) if(near_[playerid][s])
    {
        k=(near_[playerid][s]>>>16)-1;
        if(k>=first && k<last)
        {
            a=GamePos[k][0]-x; b=GamePos[k][1]-y;
            if(a*a+b*b<far && !(mirSet[playerid] && InMir(MirBox[mirSet[playerid]-1],GamePos[k][0],GamePos[k][1],GamePos[k][2]))) { have[k-first]=true; continue; }
        }
        DestroyPlayerObject(playerid,near_[playerid][s]&0xFFFF);
        near_[playerid][s]=0;
        nearCount[playerid]--;
    }
    // les plus proches d'abord
    for(new pass=0;pass<2;pass++)
    {
        lim=pass ? range*range : 100.0;
        for(k=first;k<last;k++)
        {
            if(have[k-first]) continue;
            a=GamePos[k][0]-x; b=GamePos[k][1]-y;
            if(a*a+b*b>=lim) continue;
            if(mirSet[playerid] && InMir(MirBox[mirSet[playerid]-1],GamePos[k][0],GamePos[k][1],GamePos[k][2])) continue;
            if(left<=0 || nearCount[playerid]>=MAX_NEAR) return 1;
            while(slot<MAX_NEAR && near_[playerid][slot]) slot++;
            if(slot>=MAX_NEAR) return 1;
            o=CreatePlayerObject(playerid,GameObjects[k],GamePos[k][0],GamePos[k][1],GamePos[k][2],0.0,GamePos[k][4],GamePos[k][3],floor==5 ? 150.0 : 60.0);
            if(o<=0 || o==INVALID_OBJECT_ID) return 1;
            near_[playerid][slot]=((k+1)<<16)|o;
            nearCount[playerid]++;
            have[k-first]=true;
            left--;
        }
    }
    return 1;
}
public EntryTick()
{
    new near, cars, bool:want[sizeof Doors], cells[CELLS], Float:x, Float:y, Float:z, Float:a, Float:b;
    for(new i=0;i<MAX_PLAYERS;i++)
    {
        if(!IsPlayerConnected(i)) continue;
        GetPlayerPos(i,x,y,z);
        MirrorZone(i,x,y,z);
        if((i&1)==nearTurn) PropsNear(i,x,y,z);
        if(z>11.0 && z<17.0)
        {
            new Float:r=IsPlayerInAnyVehicle(i) ? GATE_CAR : GATE_FOOT;
            if(floatabs(x-GATE_X)<r && floatabs(y-GATE_Y)<r) cars=1;
        }
        if(x<1540.0 || x>1580.0 || y<-1716.0 || y>-1636.0 || z<4.0 || z>31.2) continue;
        if(x>1552.5 && x<1559.2 && y>-1678.4 && y<-1672.8 && z>14.5 && z<18.0) near=1;
        for(new d=0;d<sizeof Doors;d++)
        {
            a=z-FloorZ[Doors[d][0]];
            if(want[d] || a<-0.5 || a>2.6) continue;
            // a : distance au mur, b : decalage le long du mur
            if(Doors[d][2]) { a=floatabs(y-DoorPos[d][0]); b=floatabs(x-DoorPos[d][1]); }
            else { a=floatabs(x-DoorPos[d][0]); b=floatabs(y-DoorPos[d][1]); }
            if(a<DOOR_RANGE && b<(Doors[d][3]?1.7:1.3)) want[d]=true;
        }
        // cellules : detection cote couloir seulement, un detenu ne s'ouvre pas tout seul
        if(z>14.5 && z<18.0) for(new c=0;c<CELLS;c++)
        {
            a=(Cell[c][1]<-1708.0) ? (y-Cell[c][1]) : (Cell[c][1]-y);
            if(a>0.10 && a<1.05 && floatabs(x-Cell[c][0])<0.75) cells[c]=1;
        }
    }
    nearTurn=1-nearTurn;
    if(near!=entryOpen) MoveEntry(near);
    if(cars!=gateOpen) MoveGate(cars);
    for(new d=0;d<sizeof Doors;d++) if(want[d]!=doorOpen[d]) MoveDoor(d,want[d]);
    for(new c=0;c<CELLS;c++)
    {
        if(cellHold[c]>0) { cellHold[c]--; cells[c]=1; }
        if(cells[c]!=cellOpen[c]) MoveCell(c,cells[c]);
    }
    return 1;
}
public OnFilterScriptInit()
{
    for(new i=0;i<MAX_PLAYERS;i++) twinMode[i]=TWIN_MODE; // joueurs deja connectes au chargement
    DisableInteriorEnterExits(); // sinon le cone jaune de GTA teleporte devant la porte
    for(new i=0;i<FILES;i++) AddSimpleModel(-1,(i==3 || i==MODEL_PANE || i==MODEL_GLOW)?BASE_GLASS:BASE_SOLID,FIRST_LSPD-i,Files[i],Txd);
    for(new i=0;i<BODY;i++) body[i]=CreateObject(FIRST_LSPD-i,Fixed[i][0],Fixed[i][1],Fixed[i][2],0.0,0.0,0.0,Fixed[i][3]);
    for(new i=0;i<2;i++)
    {
        new Float:y=LIFT_Y+(i?0.75:-0.75);
        leaf[i]=CreateObject(FIRST_LSPD-MODEL_DOOR,DOOR_X,y,DOOR_Z,0.0,0.0,i?180.0:0.0,200.0);
        pane[i]=CreateObject(FIRST_LSPD-MODEL_PANE,DOOR_X,y,DOOR_Z,0.0,0.0,i?180.0:0.0,200.0);
    }
    cabin=CreateObject(FIRST_LSPD-MODEL_CAR,LIFT_X,LIFT_Y,FloorZ[0],0.0,0.0,0.0,150.0);
    sas=CreateObject(FIRST_LSPD-MODEL_SAS,1564.0,-1677.0,SAS_Z,0.0,0.0,0.0,80.0);
    topCab=CreateObject(FIRST_LSPD-MODEL_CAR2,TOP_X,TOP_Y,SAS_Z,0.0,0.0,90.0,150.0);
    for(new i=0;i<sizeof GatePos;i++) gate[i]=CreateObject(FIRST_LSPD-MODEL_GATE,GatePos[i][0],GatePos[i][1],GatePos[i][2],0.0,0.0,GatePos[i][3],200.0);
    for(new e=0;e<2;e++)
    {
        for(new i=0;i<2;i++) topDoor[e][i]=CreateObject(FIRST_LSPD-MODEL_LANDING,TOP_X+(i?1.0:-1.0)*(e?0.30:0.88),TOP_Y+(e?-1.22:1.22),e?ROOF_Z:SAS_Z,0.0,0.0,90.0,e?150.0:60.0);
        label[FLOORS+CELLS+e]=Create3DTextLabel(e?("Vers l'etage 3 : touche Y"):("Vers l'heliport : touche Y"),INFO,TOP_X+(e?1.10:-0.94),TOP_Y+(e?-1.45:1.45),(e?ROOF_Z:SAS_Z)+1.45,4.0,0,1);
    }
    for(new k=0;k<FISH;k++)
    {
        fish[k]=CreateObject(k%3==0 ? 1599 : (k%3==1 ? 1600 : 1604),1559.05+0.035*float(k),-1677.1,29.0,0.0,0.0,0.0,25.0);
        SwimFish(k,1);
    }
    glow=CreateObject(FIRST_LSPD-MODEL_GLOW,TOP_X,-1684.6,ROOF_Z,0.0,0.0,0.0,250.0);
    yard=CreateObject(FIRST_LSPD-MODEL_YARD,1555.0,-1650.0,12.4,0.0,0.0,0.0,300.0);
    yard2=CreateObject(FIRST_LSPD-MODEL_YARD2,1555.0,-1650.0,12.4,0.0,0.0,0.0,300.0);
    roof2=CreateObject(FIRST_LSPD-MODEL_ROOF2,1568.0,-1685.0,27.4,0.0,0.0,0.0,300.0);
    for(new i=0;i<sizeof OutObjects;i++) outside[i]=CreateObject(OutObjects[i],OutPos[i][0],OutPos[i][1],OutPos[i][2],0.0,0.0,OutPos[i][3],180.0);
    roof=CreateObject(FIRST_LSPD-MODEL_ROOF,1568.0,-1685.0,27.4,0.0,0.0,0.0,300.0);
    for(new f=0;f<FLOORS;f++)
    {
        new Float:x,Float:y;
        for(new i=0;i<2;i++)
        {
            LandingPos(f,i,f?0:1,x,y);
            landing[f][i]=CreateObject(FIRST_LSPD-MODEL_LANDING,x,y,FloorZ[f],0.0,0.0,0.0,f==4 ? 60.0 : 150.0);
        }
        label[f]=Create3DTextLabel("Ascenseur : touche Y",INFO,1572.9,f==4 ? -1676.54 : -1674.64,FloorZ[f]+1.45,4.0,0,1);
    }
    for(new c=0;c<CELLS;c++)
    {
        cell[c]=CreateObject(FIRST_LSPD-MODEL_CELL,Cell[c][0],Cell[c][1],DOOR_Z,0.0,0.0,0.0,120.0);
        label[FLOORS+c]=Create3DTextLabel("Cellule automatique | Y de l'interieur",INFO,Cell[c][0],Cell[c][1],DOOR_Z+1.3,2.5,0,1);
    }
    for(new d=0;d<sizeof Doors;d++) for(new i=0;i<=Doors[d][3];i++)
    {
        new Float:x,Float:y;
        LeafPos(d,i,false,x,y);
        doorLeaf[d][i]=CreateObject(FIRST_LSPD-MODEL_LEAF-Doors[d][1],x,y,FloorZ[Doors[d][0]],0.0,0.0,(Doors[d][2]?0.0:90.0)+(((Doors[d][3] && i) || (!Doors[d][3] && Doors[d][4]>0)) ? 180.0 : 0.0),50.0);
    }
#if VEHICULES
    for(new i=0;i<sizeof Cars;i++) parked[i]=CreateVehicle(Cars[i],CarPos[i][0],CarPos[i][1],CarPos[i][2],CarPos[i][3],-1,-1,600);
#endif
#if TEXTURES_JEU
    for(new i=0;i<sizeof Skins;i++)
    {
        new model=Skins[i][0], slot=Skins[i][1], wood=Skins[i][2];
        if(model<BODY) SkinLspd(body[model],slot,wood);
        else for(new c=0;c<CELLS;c++) SkinLspd(cell[c],slot,wood);
    }
#endif
    for(new i=0;i<MAX_PLAYERS;i++) if(IsPlayerConnected(i)) RemoveLspd(i);
    entryTimer=SetTimer(txtEntry,250,true);
    mirTimer=SetTimer(txtMirror,TWIN_TIME,true);
    ready=1;
    for(new i=0;i<BODY;i++) if(!body[i] || body[i]==INVALID_OBJECT_ID) ready=0;
    for(new d=0;d<sizeof Doors;d++) for(new i=0;i<=Doors[d][3];i++) if(!doorLeaf[d][i] || doorLeaf[d][i]==INVALID_OBJECT_ID) ready=0;
    print(ready ? ("[LSPD] Commissariat charge.") : ("[LSPD] Objets incomplets : verifier models/ et la limite d'objets."));
    return 1;
}
public OnFilterScriptExit()
{
    if(entryTimer) KillTimer(entryTimer);
    if(mirTimer) KillTimer(mirTimer);
    if(liftTimer) KillTimer(liftTimer);
    if(topTimer) KillTimer(topTimer);
    ready=0;
    for(new i=0;i<MAX_PLAYERS;i++) if(IsPlayerConnected(i)) { MirrorReset(i,true); PropsClear(i); }
    for(new i=0;i<BODY;i++) DestroyObject(body[i]);
    for(new i=0;i<2;i++) { DestroyObject(leaf[i]); DestroyObject(pane[i]); }
    for(new f=0;f<FLOORS;f++) for(new i=0;i<2;i++) DestroyObject(landing[f][i]);
    DestroyObject(cabin);
    DestroyObject(roof);
    DestroyObject(sas);
    DestroyObject(glow);
    DestroyObject(yard);
    DestroyObject(yard2);
    DestroyObject(roof2);
    for(new i=0;i<sizeof OutObjects;i++) DestroyObject(outside[i]);
    DestroyObject(topCab);
    for(new e=0;e<2;e++) for(new i=0;i<2;i++) DestroyObject(topDoor[e][i]);
    for(new i=0;i<sizeof GatePos;i++) DestroyObject(gate[i]);
    for(new k=0;k<FISH;k++) DestroyObject(fish[k]);
    for(new d=0;d<sizeof Doors;d++) for(new i=0;i<=Doors[d][3];i++) DestroyObject(doorLeaf[d][i]);
#if VEHICULES
    for(new i=0;i<sizeof Cars;i++) if(parked[i]) DestroyVehicle(parked[i]);
#endif
    for(new c=0;c<CELLS;c++) DestroyObject(cell[c]);
    for(new i=0;i<sizeof label;i++) Delete3DTextLabel(label[i]);
    return 1;
}
public OnPlayerConnect(playerid)
{
    RemoveLspd(playerid);
    MirrorReset(playerid,false);
    twinAnim[playerid]=false; twinMode[playerid]=TWIN_MODE;
    nearCount[playerid]=0;
    for(new i=0;i<MAX_NEAR;i++) near_[playerid][i]=0;
    return 1;
}
public OnPlayerDisconnect(playerid,reason)
{
    MirrorReset(playerid,false);
    twinAnim[playerid]=false;
    nearCount[playerid]=0;
    for(new i=0;i<MAX_NEAR;i++) near_[playerid][i]=0;
    return 1;
}
public OnPlayerKeyStateChange(playerid,newkeys,oldkeys)
{
    if(!(newkeys & KEY_YES) || (oldkeys & KEY_YES) || GetPlayerState(playerid)!=PLAYER_STATE_ONFOOT) return 1;
    new Float:x,Float:y,Float:z,Float:cx,Float:cy,Float:cz;
    GetPlayerPos(playerid,x,y,z);
    if(x<1540.0 || x>1580.0 || y<-1716.0 || y>-1636.0 || z<4.0 || z>36.0) return 1;
    // dans la cabine principale
    new bool:inside=false;
    GetObjectPos(cabin,cx,cy,cz);
    if(floatabs(x-LIFT_X)<1.15 && floatabs(y-LIFT_Y)<1.25 && z>cz-0.3 && z<cz+2.2) inside=true;
    if(inside)
    {
        if(liftMoving) return SendClientMessage(playerid,INFO,"Ascenseur en mouvement.");
        ShowPlayerDialog(playerid,DIALOG_LIFT,DIALOG_STYLE_LIST,"Ascenseur","Etage 3 : salle de crise, acces heliport\nEtage 2 : direction, conference, cafeteria\nEtage 1 : brigades, cameras, laboratoire\nRez-de-chaussee : accueil, cellules, armurerie\nSous-sol : parking, materiel","Valider","Fermer");
        return 1;
    }
    // second ascenseur : une seule destination, il part tout de suite
    GetObjectPos(topCab,cx,cy,cz);
    if(floatabs(x-cx)<1.25 && floatabs(y-cy)<1.15 && z>cz-0.3 && z<cz+2.2)
    {
        if(topMoving) return SendClientMessage(playerid,INFO,"Ascenseur en mouvement.");
        CallTop(1-topAt);
        return SendClientMessage(playerid,INFO,topAt ? ("Direction l'etage 3.") : ("Direction l'heliport."));
    }
    for(new e=0;e<2;e++) if(IsPlayerInRangeOfPoint(playerid,1.8,TOP_X,TOP_Y+(e?-2.2:2.2),(e?ROOF_Z:SAS_Z)+1.0))
    {
        if(!CallTop(e)) return SendClientMessage(playerid,INFO,"Ascenseur en mouvement, attends son arrivee.");
        return SendClientMessage(playerid,INFO,"Ascenseur appele. Entre puis appuie sur Y pour partir.");
    }
    for(new f=0;f<FLOORS;f++) if(IsPlayerInRangeOfPoint(playerid,1.8,1572.3,LIFT_Y,FloorZ[f]+1.0))
    {
        if(liftMoving) return SendClientMessage(playerid,INFO,"Ascenseur en mouvement, attends son arrivee.");
        if(CallLift(f)) SendClientMessage(playerid,INFO,"Ascenseur appele. Entre puis appuie sur Y pour choisir l'etage.");
        return 1;
    }
    new best=-1,Float:d,Float:m=1.5;
    if(z>14.0 && z<18.0) for(new c=0;c<CELLS;c++)
    {
        d=floatsqroot((x-Cell[c][0])*(x-Cell[c][0])+(y-Cell[c][1])*(y-Cell[c][1]));
        if(d<m) { m=d; best=c; }
    }
    if(best!=-1) cellHold[best]=(cellHold[best]>0) ? 0 : 16; // ouverte 4 secondes
    return 1;
}
public OnDialogResponse(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid!=DIALOG_LIFT) return 0;
    if(!response || listitem<0 || listitem>=FLOORS) return 1;
    if(!CallLift(LiftMenu[listitem])) SendClientMessage(playerid,INFO,"Ascenseur en mouvement.");
    return 1;
}
#if TELEPORT_CMD
public OnPlayerCommandText(playerid,cmdtext[])
{
    if(!strcmp(cmdtext,"/reflet",true) && cmdtext[0])
    {
        twinMode[playerid]=(twinMode[playerid]+1)%3;
        if(twinMode[playerid]==0) return SendClientMessage(playerid,INFO,"Reflet 1/3 : marche et course, avec anticipation du ping.");
        if(twinMode[playerid]==1) return SendClientMessage(playerid,INFO,"Reflet 2/3 : marche et course, sans anticipation (reglage normal).");
        return SendClientMessage(playerid,INFO,"Reflet 3/3 : position seule, sans mouvement des jambes.");
    }
    if(strcmp(cmdtext,"/lspd",true) || !cmdtext[0]) return 0;
    if(GetPlayerState(playerid)!=PLAYER_STATE_ONFOOT) return SendClientMessage(playerid,INFO,"Mets-toi a pied pour utiliser /lspd.");
    SetPlayerInterior(playerid,0);
    SetPlayerPos(playerid,1536.0,-1675.6,13.6);
    SetPlayerFacingAngle(playerid,270.0);
    SetCameraBehindPlayer(playerid);
    return SendClientMessage(playerid,INFO,"LSPD : toutes les portes sont automatiques. Ascenseur avec la touche Y.");
}
#endif
