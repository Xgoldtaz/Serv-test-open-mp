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
#define FILES          31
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
#define MODEL_GLOW     29         // lumiere volumetrique de l'abri du toit (visible la nuit)
#define VEHICULES      1          // voitures de police et fourriere du parking (0 = aucune)
#define DOOR_RANGE     2.0
#define MAX_NEAR       300        // meubles charges en meme temps pour un joueur
#define NEAR_STEP      40         // meubles crees par passage
#define NEAR_IN        24.0       // rayon de chargement dans les etages
#define NEAR_PARK      42.0       // rayon de chargement au parking et sur le toit
#define FLOORS         5          // 0 rez-de-chaussee, 1 et 2 etages, 3 sous-sol, 4 = etage 3 (sas)
#define CELLS          11
#define LIFT_X         1574.30
#define LIFT_Y         (-1675.60)
#define DOOR_X         1555.95
#define DOOR_Z         15.20
#define SHAFT_X        1573.08
// Etage 3 : sas dans la tour. L'ascenseur principal ne peut pas traverser le toit : portes fermees,
// ses passagers passent directement de la cabine a l'arret a une cabine identique, fixe, du sas.
// Personne n'est jamais deplace pendant que la cabine bouge.
// Le second ascenseur a deux cabines fixes (sas et toit) : aucun mouvement, donc aucune collision.
#define SAS_Z          31.0
#define ROOF_Z         27.4
#define SAS_X          1569.90    // cabine principale cote sas
#define SAS_Y          (-1677.60)
#define LIFT_TIME      2200       // duree du trajet vers l'etage 3, cabine a l'arret
#define TOP_X          1564.90    // second ascenseur : sas (SAS_TOP_Y) vers toit (ROOF_Y)
#define SAS_TOP_Y      (-1669.20)
#define ROOF_Y         (-1682.50)
#define TOP_TIME       2200       // duree du trajet sas - toit, portes fermees
#define FISH           10

new const Files[FILES][] =
{
    "lspd_ext.dff","lspd_fen.dff","lspd_cour.dff","lspd_vitres.dff","lspd_park.dff",
    "lspd_n0.dff","lspd_n1.dff","lspd_n2.dff","lspd_n3.dff",
    "lspd_m0a.dff","lspd_m0b.dff","lspd_m1a.dff","lspd_m1b.dff","lspd_m2a.dff","lspd_m2b.dff","lspd_m3a.dff","lspd_m3b.dff",
    "lspd_cabine.dff","lspd_palier.dff","lspd_porte.dff","lspd_portev.dff","lspd_grille.dff",
    "lspd_p1.dff","lspd_p2.dff","lspd_p3.dff","lspd_p4.dff","lspd_p5.dff","lspd_toit.dff","lspd_sas.dff","lspd_lueur.dff","lspd_parvis.dff"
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
new const Float:FloorZ[FLOORS] = {15.2,18.3,22.4,5.2,31.0};
new const LiftMenu[FLOORS] = {4,2,1,0,3};
#include "lspd_meubles.inc"
new const Float:Cell[CELLS][2] =
{
    {1544.0800,-1709.6600},
    {1546.7800,-1709.6600},
    {1549.4800,-1709.6600},
    {1552.1800,-1709.6600},
    {1554.8800,-1709.6600},
    {1557.5800,-1709.6600},
    {1544.0800,-1706.9400},
    {1546.7800,-1706.9400},
    {1549.4800,-1706.9400},
    {1552.1800,-1706.9400},
    {1554.8800,-1706.9400}
};
new body[BODY], leaf[2], pane[2], landing[FLOORS][2], cabin, twin, glow, yard, outside[sizeof OutObjects], topDoor[2][2], topCab[2], roof, sas, fish[FISH], fishDir[FISH], Float:fishY[FISH], Float:fishZ[FISH], cell[CELLS];
new doorLeaf[sizeof Doors][2], bool:doorOpen[sizeof Doors];
new near_[MAX_PLAYERS][MAX_NEAR]; // meuble+1 dans les 16 bits hauts, objet joueur dans les 16 bits bas
new nearCount[MAX_PLAYERS], nearTurn;
#if VEHICULES
new parked[sizeof Cars];
#endif
new Text3D:label[FLOORS+CELLS+2];
new cellOpen[CELLS], cellHold[CELLS], entryOpen, liftFloor, cabFloor, liftTarget, liftMoving, topAt, topMoving, ready, entryTimer, liftTimer, topTimer;
new txtEntry[]="EntryTick", txtLift[]="LiftGo", txtTop[]="TopGo", txtInt[]="i";
forward EntryTick();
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
}
stock MoveCell(c,open)
{
    cellOpen[c]=open;
    MoveObject(cell[c],Cell[c][0]+(open?1.12:0.0),Cell[c][1],DOOR_Z,1.8);
}
stock LandingPos(floor,i,open,&Float:x,&Float:y)
{
    new Float:d=(i?1.0:-1.0)*(open?0.88:0.30);
    if(floor==4) { x=SAS_X-1.22; y=SAS_Y+d; }
    else { x=SHAFT_X; y=LIFT_Y+d; }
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
stock MoveTopDoor(end,open)
{
    for(new i=0;i<2;i++) MoveObject(topDoor[end][i],TOP_X+(i?1.0:-1.0)*(open?0.88:0.30),(end?ROOF_Y:SAS_TOP_Y)-1.22,end?ROOF_Z:SAS_Z,0.9);
}
// passagers d'une cabine arretee vers sa jumelle : meme place, pieds poses sur le plancher
stock HopPlayers(Float:x,Float:y,Float:z,Float:tx,Float:ty,Float:tz,Float:rx,Float:ry)
{
    new Float:a,Float:b,Float:c;
    for(new i=0;i<MAX_PLAYERS;i++)
    {
        if(!IsPlayerConnected(i)) continue;
        GetPlayerPos(i,a,b,c);
        a-=x; b-=y;
        if(floatabs(a)>rx || floatabs(b)>ry || c<z-0.8 || c>z+2.6) continue;
        // a l'ecart des parois
        if(a>rx-0.55) a=rx-0.55; else if(a<0.55-rx) a=0.55-rx;
        if(b>ry-0.55) b=ry-0.55; else if(b<0.55-ry) b=0.55-ry;
        SetPlayerPos(i,tx+a,ty+b,tz+1.02);
        PropsNear(i,tx+a,ty+b,tz+1.02);
    }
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
// 0 : depart, 1 : changement de cabine (tout est immobile), 2 : ouverture
public LiftGo(stage)
{
    liftTimer=0;
    if(!stage)
    {
        // vers le sas : la cabine reste a son etage. Depuis le sas : elle rejoint d'abord l'etage demande, vide.
        if(liftTarget==4 || (liftFloor==4 && cabFloor==liftTarget)) { liftMoving=2; liftTimer=SetTimerEx(txtLift,LIFT_TIME,false,txtInt,1); }
        else { liftMoving=(liftFloor==4) ? 2 : 3; MoveObject(cabin,LIFT_X,LIFT_Y,FloorZ[liftTarget],(liftFloor==4) ? 5.0 : 2.2); }
    }
    else if(stage==1)
    {
        if(liftFloor==4) HopPlayers(SAS_X,SAS_Y,SAS_Z,LIFT_X,LIFT_Y,FloorZ[liftTarget],1.10,1.18);
        else HopPlayers(LIFT_X,LIFT_Y,FloorZ[cabFloor],SAS_X,SAS_Y,SAS_Z,1.10,1.18);
        liftTimer=SetTimerEx(txtLift,700,false,txtInt,2);
    }
    else { liftMoving=0; liftFloor=liftTarget; MoveLanding(liftFloor,1); }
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
    topTimer=0;
    if(!stage) topTimer=SetTimerEx(txtTop,TOP_TIME,false,txtInt,1);
    else if(stage==1)
    {
        if(topAt) HopPlayers(TOP_X,ROOF_Y,ROOF_Z,TOP_X,SAS_TOP_Y,SAS_Z,1.18,1.10);
        else HopPlayers(TOP_X,SAS_TOP_Y,SAS_Z,TOP_X,ROOF_Y,ROOF_Z,1.18,1.10);
        topTimer=SetTimerEx(txtTop,700,false,txtInt,2);
    }
    else { topMoving=0; topAt=1-topAt; MoveTopDoor(topAt,1); }
    return 1;
}
// va-et-vient dans la partie centrale du bac ; la position est recalee a chaque demi-tour
stock SwimFish(k,first)
{
    new Float:x=1559.05+0.035*float(k), Float:t=0.8+0.05*float(random(11));
    if(first) fishY[k]=-1677.1+0.24*float(k-5), fishZ[k]=32.30+0.06*float((k*7)%10), fishDir[k]=k&1;
    SetObjectPos(fish[k],x,fishY[k],fishZ[k]);
    fishDir[k]=1-fishDir[k];
    SetObjectRot(fish[k],0.0,0.0,fishDir[k] ? 0.0 : 180.0);
    fishY[k]=-1677.1+(fishDir[k] ? t : -t);
    fishZ[k]=32.25+0.05*float(random(14));
    MoveObject(fish[k],x,fishY[k],fishZ[k],0.14+0.02*float(random(9)));
}
public OnObjectMoved(objectid)
{
    if(!ready) return 1;
    if(objectid==cabin)
    {
        cabFloor=liftTarget;
        if(liftMoving==2) liftTimer=SetTimerEx(txtLift,500,false,txtInt,1); // cabine vide arrivee et immobile
        else if(liftMoving==3) { liftMoving=0; liftFloor=liftTarget; MoveLanding(liftFloor,1); }
    }
    else for(new k=0;k<FISH;k++) if(objectid==fish[k]) { SwimFish(k,0); break; }
    return 1;
}
// Mobilier : cree pour chaque joueur, a son niveau et autour de lui seulement.
// Le client et le serveur plafonnent a 1000 objets : tout charger d'un coup fait planter le jeu.
stock PropFloor(Float:x,Float:y,Float:z)
{
    if(x<1505.0 || x>1630.0 || y<-1740.0 || y>-1615.0 || z>70.0 || z<2.0) return -1;
    return z<12.4 ? 3 : (z<18.2 ? 0 : (z<22.2 ? 1 : (z<26.6 ? 2 : ((z>29.6 && z<35.0 && x>1557.7 && x<1572.1 && y>-1683.9 && y<-1667.3) ? 4 : 5))));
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
            if(a*a+b*b<far) { have[k-first]=true; continue; }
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
    new near, bool:want[sizeof Doors], cells[CELLS], Float:x, Float:y, Float:z, Float:a, Float:b;
    for(new i=0;i<MAX_PLAYERS;i++)
    {
        if(!IsPlayerConnected(i)) continue;
        GetPlayerPos(i,x,y,z);
        if((i&1)==nearTurn) PropsNear(i,x,y,z);
        if(x<1540.0 || x>1580.0 || y<-1716.0 || y>-1636.0 || z<4.0 || z>27.0) continue;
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
    sas=CreateObject(FIRST_LSPD-MODEL_SAS,1564.0,-1677.0,SAS_Z,0.0,0.0,0.0,60.0);
    twin=CreateObject(FIRST_LSPD-MODEL_CAR,SAS_X,SAS_Y,SAS_Z,0.0,0.0,0.0,60.0);
    topCab[0]=CreateObject(FIRST_LSPD-MODEL_CAR,TOP_X,SAS_TOP_Y,SAS_Z,0.0,0.0,90.0,60.0);
    topCab[1]=CreateObject(FIRST_LSPD-MODEL_CAR,TOP_X,ROOF_Y,ROOF_Z,0.0,0.0,90.0,60.0);
    for(new e=0;e<2;e++)
    {
        for(new i=0;i<2;i++) topDoor[e][i]=CreateObject(FIRST_LSPD-MODEL_LANDING,TOP_X+(i?1.0:-1.0)*(e?0.30:0.88),(e?ROOF_Y:SAS_TOP_Y)-1.22,e?ROOF_Z:SAS_Z,0.0,0.0,90.0,e?150.0:60.0);
        label[FLOORS+CELLS+e]=Create3DTextLabel(e?("Ascenseur du sas : touche Y"):("Ascenseur du toit : touche Y"),INFO,TOP_X+0.94,(e?ROOF_Y:SAS_TOP_Y)-1.42,(e?ROOF_Z:SAS_Z)+1.45,4.0,0,1);
    }
    for(new k=0;k<FISH;k++)
    {
        fish[k]=CreateObject(k%3==0 ? 1599 : (k%3==1 ? 1600 : 1604),1559.05+0.035*float(k),-1677.1,32.5,0.0,0.0,0.0,25.0);
        SwimFish(k,1);
    }
    glow=CreateObject(FIRST_LSPD-MODEL_GLOW,TOP_X,-1684.6,ROOF_Z,0.0,0.0,0.0,250.0);
    yard=CreateObject(FIRST_LSPD-MODEL_YARD,1555.0,-1650.0,12.4,0.0,0.0,0.0,300.0);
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
        label[f]=Create3DTextLabel("Ascenseur : touche Y",INFO,f==4 ? 1568.45 : 1572.9,f==4 ? -1676.64 : -1674.64,FloorZ[f]+1.45,4.0,0,1);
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
    ready=1;
    for(new i=0;i<BODY;i++) if(!body[i] || body[i]==INVALID_OBJECT_ID) ready=0;
    for(new d=0;d<sizeof Doors;d++) for(new i=0;i<=Doors[d][3];i++) if(!doorLeaf[d][i] || doorLeaf[d][i]==INVALID_OBJECT_ID) ready=0;
    print(ready ? ("[LSPD] Commissariat charge.") : ("[LSPD] Objets incomplets : verifier models/ et la limite d'objets."));
    return 1;
}
public OnFilterScriptExit()
{
    if(entryTimer) KillTimer(entryTimer);
    if(liftTimer) KillTimer(liftTimer);
    if(topTimer) KillTimer(topTimer);
    ready=0;
    for(new i=0;i<MAX_PLAYERS;i++) if(IsPlayerConnected(i)) PropsClear(i);
    for(new i=0;i<BODY;i++) DestroyObject(body[i]);
    for(new i=0;i<2;i++) { DestroyObject(leaf[i]); DestroyObject(pane[i]); }
    for(new f=0;f<FLOORS;f++) for(new i=0;i<2;i++) DestroyObject(landing[f][i]);
    DestroyObject(cabin);
    DestroyObject(roof);
    DestroyObject(sas);
    DestroyObject(glow);
    DestroyObject(yard);
    for(new i=0;i<sizeof OutObjects;i++) DestroyObject(outside[i]);
    DestroyObject(twin);
    for(new e=0;e<2;e++) { DestroyObject(topCab[e]); for(new i=0;i<2;i++) DestroyObject(topDoor[e][i]); }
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
    nearCount[playerid]=0;
    for(new i=0;i<MAX_NEAR;i++) near_[playerid][i]=0;
    return 1;
}
public OnPlayerDisconnect(playerid,reason)
{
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
    // dans la cabine principale (ou sa jumelle du sas)
    new bool:inside=false;
    GetObjectPos(cabin,cx,cy,cz);
    if(floatabs(x-LIFT_X)<1.15 && floatabs(y-LIFT_Y)<1.25 && z>cz-0.3 && z<cz+2.2) inside=true;
    GetObjectPos(twin,cx,cy,cz);
    if(floatabs(x-SAS_X)<1.15 && floatabs(y-SAS_Y)<1.25 && z>cz-0.3 && z<cz+2.2) inside=true;
    if(inside)
    {
        if(liftMoving) return SendClientMessage(playerid,INFO,"Ascenseur en mouvement.");
        ShowPlayerDialog(playerid,DIALOG_LIFT,DIALOG_STYLE_LIST,"Ascenseur","Etage 3 : sas, acces au toit\nEtage 2 : direction, conference, cafeteria\nEtage 1 : brigades, cameras, laboratoire\nRez-de-chaussee : accueil, cellules, armurerie\nSous-sol : parking, materiel","Valider","Fermer");
        return 1;
    }
    // second ascenseur : une seule destination, il part tout de suite
    for(new e=0;e<2;e++)
    {
        GetObjectPos(topCab[e],cx,cy,cz);
        if(floatabs(x-cx)<1.25 && floatabs(y-cy)<1.15 && z>cz-0.3 && z<cz+2.2)
        {
            if(topMoving) return SendClientMessage(playerid,INFO,"Ascenseur en mouvement.");
            CallTop(1-e);
            return SendClientMessage(playerid,INFO,e ? ("Direction le sas de l'etage 3.") : ("Direction le toit."));
        }
        if(IsPlayerInRangeOfPoint(playerid,1.8,TOP_X,(e?ROOF_Y:SAS_TOP_Y)-2.0,(e?ROOF_Z:SAS_Z)+1.0))
        {
            if(!CallTop(e)) return SendClientMessage(playerid,INFO,"Ascenseur en mouvement, attends son arrivee.");
            return SendClientMessage(playerid,INFO,"Ascenseur appele. Entre puis appuie sur Y pour partir.");
        }
    }
    for(new f=0;f<FLOORS;f++) if(IsPlayerInRangeOfPoint(playerid,1.8,f==4 ? SAS_X-2.0 : 1572.3,f==4 ? SAS_Y : LIFT_Y,FloorZ[f]+1.0))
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
    if(strcmp(cmdtext,"/lspd",true) || !cmdtext[0]) return 0;
    if(GetPlayerState(playerid)!=PLAYER_STATE_ONFOOT) return SendClientMessage(playerid,INFO,"Mets-toi a pied pour utiliser /lspd.");
    SetPlayerInterior(playerid,0);
    SetPlayerPos(playerid,1536.0,-1675.6,13.6);
    SetPlayerFacingAngle(playerid,270.0);
    SetCameraBehindPlayer(playerid);
    return SendClientMessage(playerid,INFO,"LSPD : toutes les portes sont automatiques. Ascenseur avec la touche Y.");
}
#endif
