#include <a_samp>

#define INFO 0xBCE7FFFF
#define CITY_COUNT 3

new const Float:City[CITY_COUNT][4] =
{
    {1481.10, -1740.20, 13.65, 0.0},   // Los Santos, Pershing Square
    {-1985.60, 138.90, 27.80, 90.0},  // San Fierro, Doherty
    {2028.50, 1008.30, 10.95, 90.0}   // Las Venturas, Strip
};
new cityId[MAX_PLAYERS], personal[MAX_PLAYERS], lastVehicle[MAX_PLAYERS];
new title[] = "Balade libre | Noel HD";

main() {}

// Nom du fichier sans extension et fonction de controle du filterscript.
// 0 = absent, 1 = pret, 2 = present mais initialisation incomplete.
new const BaladeScripts[][] = {"noel"};
new const BaladeChecks[][] = {"BaladeNoelStatus"};
new checkTimer;
new checkName[] = "CheckBaladeScripts";
forward CheckBaladeScripts();

stock LoadBaladeScripts()
{
    new command[96];
    for(new i=0;i<sizeof BaladeScripts;i++)
    {
        if(CallRemoteFunction(BaladeChecks[i],"")) continue;
        format(command,sizeof command,"loadfs %s",BaladeScripts[i]);
        printf("[Balade] Chargement de %s.amx",BaladeScripts[i]);
        SendRconCommand(command);
    }
    checkTimer=SetTimer(checkName,1000,false);
}

public CheckBaladeScripts()
{
    checkTimer=0;
    for(new i=0;i<sizeof BaladeScripts;i++)
    {
        switch(CallRemoteFunction(BaladeChecks[i],""))
        {
            case 1: printf("[Balade] %s.amx actif.",BaladeScripts[i]);
            case 2: printf("[Balade] %s.amx non initialise. Verifier les logs du script.",BaladeScripts[i]);
            default: printf("[Balade] %s.amx sans reponse. Verifier filterscripts et la version AMX.",BaladeScripts[i]);
        }
    }
    return 1;
}

stock ClearVehicle(playerid)
{
    new car=personal[playerid];
    personal[playerid]=0;
    if(car && GetVehicleModel(car)!=0) DestroyVehicle(car);
}
stock SpawnCity(playerid)
{
    new i=cityId[playerid];
    SetSpawnInfo(playerid,NO_TEAM,23,City[i][0],City[i][1],City[i][2],City[i][3],0,0,0,0,0,0);
}
stock Travel(playerid,i)
{
    if(IsPlayerInAnyVehicle(playerid))
        return SendClientMessage(playerid,INFO,"Descends du vehicule avant de changer de ville.");
    cityId[playerid]=i;
    SpawnCity(playerid);
    SetPlayerInterior(playerid,0);
    SetPlayerVirtualWorld(playerid,0);
    SetPlayerPos(playerid,City[i][0],City[i][1],City[i][2]);
    SetPlayerFacingAngle(playerid,City[i][3]);
    SetCameraBehindPlayer(playerid);
    return 1;
}
stock Ride(playerid,model)
{
    if(GetPlayerState(playerid)!=PLAYER_STATE_ONFOOT)
        return SendClientMessage(playerid,INFO,"Mets-toi a pied dans un espace libre.");
    if(lastVehicle[playerid] && gettime()-lastVehicle[playerid]<3)
        return SendClientMessage(playerid,INFO,"Attends 3 secondes entre deux creations.");
    new Float:x,Float:y,Float:z,Float:a;
    GetPlayerPos(playerid,x,y,z);
    GetPlayerFacingAngle(playerid,a);
    ClearVehicle(playerid);
    new car=CreateVehicle(model,x-3.5*floatsin(a,degrees),y+3.5*floatcos(a,degrees),z+0.6,a,-1,-1,-1);
    if(!car || car==INVALID_VEHICLE_ID)
        return SendClientMessage(playerid,INFO,"Impossible de creer le vehicule.");
    personal[playerid]=car;
    lastVehicle[playerid]=gettime();
    PutPlayerInVehicle(playerid,car,0);
    return 1;
}
public OnGameModeInit()
{
    SetGameModeText(title);
    UsePlayerPedAnims();
    SetWeather(2);
    SetWorldTime(12);
    AddPlayerClass(23,City[0][0],City[0][1],City[0][2],City[0][3],0,0,0,0,0,0);
    LoadBaladeScripts();
    print("[Balade] Mode libre charge.");
    return 1;
}
public OnGameModeExit()
{
    if(checkTimer) KillTimer(checkTimer);
    for(new i=0;i<MAX_PLAYERS;i++) if(personal[i]) ClearVehicle(i);
    return 1;
}
public OnPlayerConnect(playerid)
{
    cityId[playerid]=0;
    personal[playerid]=0;
    lastVehicle[playerid]=0;
    return 1;
}
public OnPlayerRequestClass(playerid,classid)
{
    SpawnCity(playerid);
    SetPlayerPos(playerid,City[0][0],City[0][1],City[0][2]);
    SetPlayerFacingAngle(playerid,0.0);
    SetPlayerCameraPos(playerid,1481.10,-1736.20,14.55);
    SetPlayerCameraLookAt(playerid,1481.10,-1740.20,14.05);
    return 1;
}
public OnPlayerSpawn(playerid)
{
    SetPlayerInterior(playerid,0);
    SetPlayerVirtualWorld(playerid,0);
    SetCameraBehindPlayer(playerid);
    SendClientMessage(playerid,INFO,"Balade libre | /voiture /moto /heli | /ls /sf /lv | /jour /nuit | /aide");
    return 1;
}
public OnPlayerDisconnect(playerid,reason)
{
    ClearVehicle(playerid);
    return 1;
}
public OnPlayerCommandText(playerid,cmdtext[])
{
    if(!strcmp(cmdtext,"/aide",true))
    {
        SendClientMessage(playerid,INFO,"A pied : /ls Los Santos, /sf San Fierro, /lv Las Venturas.");
        SendClientMessage(playerid,INFO,"/voiture ou /car, /moto, /heli, /retirer | Un vehicule personnel a la fois.");
        return SendClientMessage(playerid,INFO,"/jour ou /nuit pour ton ecran | /noel pour les decorations.");
    }
    if(!IsPlayerSpawnedLocal(playerid)) return 0;
    if(!strcmp(cmdtext,"/ls",true)) return Travel(playerid,0);
    if(!strcmp(cmdtext,"/sf",true)) return Travel(playerid,1);
    if(!strcmp(cmdtext,"/lv",true)) return Travel(playerid,2);
    if(!strcmp(cmdtext,"/voiture",true) || !strcmp(cmdtext,"/car",true)) return Ride(playerid,411);
    if(!strcmp(cmdtext,"/moto",true)) return Ride(playerid,522);
    if(!strcmp(cmdtext,"/heli",true)) return Ride(playerid,487);
    if(!strcmp(cmdtext,"/retirer",true))
    {
        ClearVehicle(playerid);
        return SendClientMessage(playerid,INFO,"Aucun vehicule personnel actif.");
    }
    if(!strcmp(cmdtext,"/jour",true)) return SetPlayerTime(playerid,12,0);
    if(!strcmp(cmdtext,"/nuit",true)) return SetPlayerTime(playerid,23,0);
    return 0;
}
stock IsPlayerSpawnedLocal(playerid)
{
    new st=GetPlayerState(playerid);
    return st==PLAYER_STATE_ONFOOT || st==PLAYER_STATE_DRIVER || st==PLAYER_STATE_PASSENGER;
}
