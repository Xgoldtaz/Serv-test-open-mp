#include <a_samp>

// Commissariat de Los Santos amenage : portes automatiques, ascenseur, cellules.
// Placer les fichiers lspd*.dff et lspd.txd dans le dossier models/.

#define FIRST_LSPD     (-20000)   // 27 numeros decroissants, jusqu'a -20026
#define BASE_SOLID     19059
#define BASE_GLASS     19605
#define DIALOG_LIFT    20500
#define TELEPORT_CMD   1          // 0 = desactive la commande /lspd
#define INFO           0xBCE7FFFF

#define TEXTURES_JEU   1          // textures de GTA sur les meubles sur mesure (0 = textures du pack)
#define FILES          27
#define BODY           17
#define MODEL_CAR      17
#define MODEL_LANDING  18
#define MODEL_DOOR     19
#define MODEL_PANE     20
#define MODEL_CELL     21
#define MODEL_LEAF     22         // puis bois, metal, metal large, double, petit double
#define VEHICULES      1          // voitures de police et fourriere du parking (0 = aucune)
#define DOOR_RANGE     2.0
#define FLOORS         4          // 0 rez-de-chaussee, 1 et 2 etages, 3 sous-sol
#define CELLS          11
#define LIFT_X         1574.30
#define LIFT_Y         (-1675.60)
#define DOOR_X         1555.95
#define DOOR_Z         15.20
#define SHAFT_X        1573.08

new const Files[FILES][] =
{
    "lspd_ext.dff","lspd_fen.dff","lspd_cour.dff","lspd_vitres.dff","lspd_park.dff",
    "lspd_n0.dff","lspd_n1.dff","lspd_n2.dff","lspd_n3.dff",
    "lspd_m0a.dff","lspd_m0b.dff","lspd_m1a.dff","lspd_m1b.dff","lspd_m2a.dff","lspd_m2b.dff","lspd_m3a.dff","lspd_m3b.dff",
    "lspd_cabine.dff","lspd_palier.dff","lspd_porte.dff","lspd_portev.dff","lspd_grille.dff",
    "lspd_p1.dff","lspd_p2.dff","lspd_p3.dff","lspd_p4.dff","lspd_p5.dff"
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
new const Float:FloorZ[FLOORS] = {15.2,18.3,22.4,5.2};
new const LiftMenu[FLOORS] = {2,1,0,3};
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
new body[BODY], leaf[2], pane[2], landing[FLOORS][2], cabin, cell[CELLS], furniture[sizeof GameObjects];
new doorLeaf[sizeof Doors][2], bool:doorOpen[sizeof Doors];
new smallObj[MAX_PLAYERS][MAX_SMALL], smallFloor[MAX_PLAYERS], smallTurn;
#if VEHICULES
new parked[sizeof Cars];
#endif
new Text3D:label[FLOORS+CELLS];
new cellOpen[CELLS], cellHold[CELLS], entryOpen, liftFloor, liftMoving, ready, entryTimer, liftTimer;
new txtEntry[]="EntryTick", txtLift[]="LiftGo", txtInt[]="i";
forward EntryTick();
forward LiftGo(target);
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
stock MoveLanding(floor,open)
{
    for(new i=0;i<2;i++) MoveObject(landing[floor][i],SHAFT_X,LIFT_Y+(i?1.0:-1.0)*(open?0.88:0.30),FloorZ[floor],0.9);
}
stock CallLift(target)
{
    if(liftMoving) return 0;
    if(target==liftFloor) { MoveLanding(target,1); return 1; }
    liftMoving=1;
    MoveLanding(liftFloor,0);
    liftTimer=SetTimerEx(txtLift,900,false,txtInt,target);
    return 1;
}
public LiftGo(target)
{
    liftTimer=0;
    liftFloor=target;
    MoveObject(cabin,LIFT_X,LIFT_Y,FloorZ[target],2.2);
    return 1;
}
public OnObjectMoved(objectid)
{
    if(ready && objectid==cabin && liftMoving)
    {
        liftMoving=0;
        MoveLanding(liftFloor,1);
    }
    return 1;
}
// petits accessoires : crees pour le joueur, seulement au niveau ou il se trouve
stock SmallProps(playerid,floor)
{
    new old=smallFloor[playerid]-1, n;
    if(old==floor) return 1;
    if(old>=0) for(new i=0;i<SmallStart[old+1]-SmallStart[old];i++) if(smallObj[playerid][i])
    {
        DestroyPlayerObject(playerid,smallObj[playerid][i]);
        smallObj[playerid][i]=0;
    }
    smallFloor[playerid]=floor+1;
    if(floor>=0) for(new i=SmallStart[floor];i<SmallStart[floor+1];i++)
    {
        n=CreatePlayerObject(playerid,SmallObjects[i],SmallPos[i][0],SmallPos[i][1],SmallPos[i][2],0.0,0.0,SmallPos[i][3],45.0);
        smallObj[playerid][i-SmallStart[floor]]=(n==INVALID_OBJECT_ID) ? 0 : n;
    }
    return 1;
}
stock SmallCheck(playerid,Float:x,Float:y,Float:z)
{
    if(x<1518.0 || x>1618.0 || y<-1728.0 || y>-1628.0 || z>30.0 || z<2.0) return SmallProps(playerid,-1);
    return SmallProps(playerid,z<12.4 ? 3 : (z<18.2 ? 0 : (z<22.2 ? 1 : 2)));
}
public EntryTick()
{
    new near, bool:want[sizeof Doors], cells[CELLS], Float:x, Float:y, Float:z, Float:a, Float:b;
    for(new i=0;i<MAX_PLAYERS;i++)
    {
        if(!IsPlayerConnected(i)) continue;
        GetPlayerPos(i,x,y,z);
        if(!smallTurn) SmallCheck(i,x,y,z);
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
    smallTurn=(smallTurn+1)%3;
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
    for(new i=0;i<FILES;i++) AddSimpleModel(-1,(i==3 || i==MODEL_PANE)?BASE_GLASS:BASE_SOLID,FIRST_LSPD-i,Files[i],Txd);
    for(new i=0;i<BODY;i++) body[i]=CreateObject(FIRST_LSPD-i,Fixed[i][0],Fixed[i][1],Fixed[i][2],0.0,0.0,0.0,Fixed[i][3]);
    for(new i=0;i<2;i++)
    {
        new Float:y=LIFT_Y+(i?0.75:-0.75);
        leaf[i]=CreateObject(FIRST_LSPD-MODEL_DOOR,DOOR_X,y,DOOR_Z,0.0,0.0,i?180.0:0.0,200.0);
        pane[i]=CreateObject(FIRST_LSPD-MODEL_PANE,DOOR_X,y,DOOR_Z,0.0,0.0,i?180.0:0.0,200.0);
    }
    cabin=CreateObject(FIRST_LSPD-MODEL_CAR,LIFT_X,LIFT_Y,FloorZ[0],0.0,0.0,0.0,150.0);
    for(new f=0;f<FLOORS;f++)
    {
        for(new i=0;i<2;i++) landing[f][i]=CreateObject(FIRST_LSPD-MODEL_LANDING,SHAFT_X,LIFT_Y+(i?1.0:-1.0)*(f?0.30:0.88),FloorZ[f],0.0,0.0,0.0,150.0);
        label[f]=Create3DTextLabel("Ascenseur : touche Y",INFO,1572.9,-1674.64,FloorZ[f]+1.45,4.0,0,1);
    }
    for(new c=0;c<CELLS;c++)
    {
        cell[c]=CreateObject(FIRST_LSPD-MODEL_CELL,Cell[c][0],Cell[c][1],DOOR_Z,0.0,0.0,0.0,120.0);
        label[FLOORS+c]=Create3DTextLabel("Cellule automatique | Y de l'interieur",INFO,Cell[c][0],Cell[c][1],DOOR_Z+1.3,2.5,0,1);
    }
    for(new i=0;i<sizeof GameObjects;i++)
        furniture[i]=CreateObject(GameObjects[i],GamePos[i][0],GamePos[i][1],GamePos[i][2],0.0,GamePos[i][4],GamePos[i][3],GameObjects[i]==2653 ? 120.0 : 60.0);
    for(new d=0;d<sizeof Doors;d++) for(new i=0;i<=Doors[d][3];i++)
    {
        new Float:x,Float:y;
        LeafPos(d,i,false,x,y);
        doorLeaf[d][i]=CreateObject(FIRST_LSPD-MODEL_LEAF-Doors[d][1],x,y,FloorZ[Doors[d][0]],0.0,0.0,(Doors[d][2]?0.0:90.0)+(((Doors[d][3] && i) || (!Doors[d][3] && Doors[d][4]>0)) ? 180.0 : 0.0),80.0);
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
    print(ready ? ("[LSPD] Commissariat charge.") : ("[LSPD] Objets incomplets : verifier models/ et la limite d'objets."));
    return 1;
}
public OnFilterScriptExit()
{
    if(entryTimer) KillTimer(entryTimer);
    if(liftTimer) KillTimer(liftTimer);
    ready=0;
    for(new i=0;i<MAX_PLAYERS;i++) if(IsPlayerConnected(i)) SmallProps(i,-1);
    for(new i=0;i<BODY;i++) DestroyObject(body[i]);
    for(new i=0;i<2;i++) { DestroyObject(leaf[i]); DestroyObject(pane[i]); }
    for(new f=0;f<FLOORS;f++) for(new i=0;i<2;i++) DestroyObject(landing[f][i]);
    DestroyObject(cabin);
    for(new d=0;d<sizeof Doors;d++) for(new i=0;i<=Doors[d][3];i++) DestroyObject(doorLeaf[d][i]);
#if VEHICULES
    for(new i=0;i<sizeof Cars;i++) if(parked[i]) DestroyVehicle(parked[i]);
#endif
    for(new i=0;i<sizeof GameObjects;i++) DestroyObject(furniture[i]);
    for(new c=0;c<CELLS;c++) DestroyObject(cell[c]);
    for(new i=0;i<sizeof label;i++) Delete3DTextLabel(label[i]);
    return 1;
}
public OnPlayerConnect(playerid)
{
    RemoveLspd(playerid);
    smallFloor[playerid]=0;
    for(new i=0;i<MAX_SMALL;i++) smallObj[playerid][i]=0;
    return 1;
}
public OnPlayerDisconnect(playerid,reason)
{
    smallFloor[playerid]=0;
    return 1;
}
public OnPlayerKeyStateChange(playerid,newkeys,oldkeys)
{
    if(!(newkeys & KEY_YES) || (oldkeys & KEY_YES) || GetPlayerState(playerid)!=PLAYER_STATE_ONFOOT) return 1;
    new Float:x,Float:y,Float:z,Float:cx,Float:cy,Float:cz;
    GetPlayerPos(playerid,x,y,z);
    if(x<1540.0 || x>1580.0 || y<-1716.0 || y>-1636.0 || z<4.0 || z>27.0) return 1;
    GetObjectPos(cabin,cx,cy,cz);
    if(x>1573.15 && x<1575.6 && y>-1676.9 && y<-1674.3 && z>cz-0.3 && z<cz+2.2)
    {
        if(liftMoving) return SendClientMessage(playerid,INFO,"Ascenseur en mouvement.");
        ShowPlayerDialog(playerid,DIALOG_LIFT,DIALOG_STYLE_LIST,"Ascenseur","Etage 2 : direction, conference, cafeteria\nEtage 1 : brigades, cameras, laboratoire\nRez-de-chaussee : accueil, cellules, armurerie\nSous-sol : parking, materiel","Valider","Fermer");
        return 1;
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
    if(strcmp(cmdtext,"/lspd",true) || !cmdtext[0]) return 0;
    if(GetPlayerState(playerid)!=PLAYER_STATE_ONFOOT) return SendClientMessage(playerid,INFO,"Mets-toi a pied pour utiliser /lspd.");
    SetPlayerInterior(playerid,0);
    SetPlayerPos(playerid,1536.0,-1675.6,13.6);
    SetPlayerFacingAngle(playerid,270.0);
    SetCameraBehindPlayer(playerid);
    return SendClientMessage(playerid,INFO,"LSPD : toutes les portes sont automatiques. Ascenseur avec la touche Y.");
}
#endif
