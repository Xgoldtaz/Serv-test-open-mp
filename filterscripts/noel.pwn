#define FILTERSCRIPT
#include <a_samp>
#if !defined AddSimpleModel
    native AddSimpleModel(virtualworld, baseid, newid, const dffname[], const txdname[]);
#endif

#define LIMIT_NOEL 128
#define D_MENU 28440
#define D_MODELS 28441
#define D_CONFIRM 28442
#define MSG(%0,%1) SendClientMessage(%0,0xC5E7FFFF,%1)
// Modele de base : petit objet, sans grande collision (19379 est un mur).
#define BASE_MODEL 19586
#define SPAWN_DIST 6.0
// true : modeles animes par le client. false : modeles a couleurs fixes.
new bool:animNoel=true;
#define FIRST_MODEL (-18502)
#define FIRST_FIXED (-18512)

enum { FREE_NOEL, PICK_EDIT, PICK_DEL, MOVING, ASK_DEL }
new const Names[][] = {"comete","flocon","sapin","couronne","aurore","cascade","zenith","duo"};
// Milieu de chaque modele sur son axe X, pour le centrer devant le joueur.
new const Float:CenterX[] = {-0.51,-0.94,-0.94,-0.94,-0.59,-0.65,-0.65,0.60};
new DB:base, bool:ready;
new obj[LIMIT_NOEL], kind[LIMIT_NOEL], owner[LIMIT_NOEL], bool:draft[LIMIT_NOEL];
new mode[MAX_PLAYERS], target[MAX_PLAYERS];
new txtNoel1[] = "Noel | Suppression";
new txtNoel2[] = "Supprimer";
new txtNoel3[] = "Annuler";
new txtNoel4[] = "Noel | Decorations";
new txtNoel5[] = "Ajouter\nModifier\nSupprimer\nLister les decorations proches";
new txtNoel6[] = "Choisir";
new txtNoel7[] = "Fermer";
new txtNoel8[] = "Noel | Modeles";
new txtNoel9[] = "1. Comete\n2. Flocon\n3. Sapin\n4. Couronne\n5. Aurore\n6. Cascade\n7. Zenith\n8. Duo";
new txtNoel10[] = "Placer";
new txtNoel11[] = "Retour";
new txtNoel12[] = "/noel";
new txtNoel13[] = "/noel add";
new txtNoel14[] = "/noel list";
new txtNoel15[] = "noel.db";
new txtNoel16[] = "CREATE TABLE IF NOT EXISTS decos(id INTEGER PRIMARY KEY,k INTEGER,x REAL,y REAL,z REAL,a REAL,b REAL,c REAL)";
new txtNoel17[] = "SELECT id,k,x,y,z,a,b,c FROM decos ORDER BY id";

stock Allowed(p) return IsPlayerAdmin(p);
stock SqlRun(sql[])
{
    new DBResult:r = db_query(base,sql);
    if (!r) return 0;
    db_free_result(r);
    return 1;
}
// Aucun SetObjectMaterial ici : changer une couleur retire l'eclairage
// integre au modele et le rend noir. L'animation est dans les fichiers DFF.
stock SpawnNoel(i,k,Float:x,Float:y,Float:z,Float:a,Float:b,Float:c)
{
    new o=CreateObject((animNoel ? FIRST_MODEL : FIRST_FIXED)-k,x,y,z,a,b,c,120.0);
    if (o==INVALID_OBJECT_ID || !o) return 0;
    obj[i]=o;
    kind[i]=k;
    return 1;
}
// Recree les decorations avec l'autre jeu de modeles.
stock SwitchNoel(p)
{
    for(new i=0;i<LIMIT_NOEL;i++) if(obj[i] && owner[i])
        return MSG(p,"Une decoration est en cours de modification. Reessaie ensuite.");
    animNoel=!animNoel;
    new lost;
    for(new i=0;i<LIMIT_NOEL;i++) if(obj[i])
    {
        new Float:x,Float:y,Float:z,Float:a,Float:b,Float:c;
        GetObjectPos(obj[i],x,y,z);
        GetObjectRot(obj[i],a,b,c);
        DestroyObject(obj[i]);
        obj[i]=0;
        if(!SpawnNoel(i,kind[i],x,y,z,a,b,c)) lost++;
    }
    if(lost) return MSG(p,"Certaines decorations n'ont pas pu etre recreees. Redemarre le serveur.");
    if(animNoel) return MSG(p,"Animation activee.");
    return MSG(p,"Animation coupee : couleurs fixes.");
}
stock RemoveNoel(i)
{
    if(obj[i]) DestroyObject(obj[i]);
    obj[i]=0;
    draft[i]=false;
    owner[i]=0;
}
stock ResetNoel(p,stop)
{
    new i=target[p], prior=mode[p];
    mode[p]=FREE_NOEL;
    target[p]=-1;
    if(stop && (prior==MOVING || prior==PICK_EDIT || prior==PICK_DEL)) CancelEdit(p);
    if(i>=0 && owner[i]==p+1)
    {
        owner[i]=0;
        if(draft[i]) RemoveNoel(i);
        else if(prior==MOVING && obj[i])
        {
            new Float:x,Float:y,Float:z;
            GetObjectPos(obj[i],x,y,z);
            SetObjectPos(obj[i],x,y,z);
            GetObjectRot(obj[i],x,y,z);
            SetObjectRot(obj[i],x,y,z);
        }
    }
    return 1;
}
forward BaladeNoelStatus();
public BaladeNoelStatus()
{
    return ready ? 1 : 2;
}

public OnFilterScriptInit()
{
    new file[32];
    for(new k=0;k<sizeof Names;k++)
    {
        format(file,sizeof file,"%s.dff",Names[k]);
        if(!AddSimpleModel(-1,BASE_MODEL,FIRST_MODEL-k,file,"noel.txd"))
        {
            printf("[Noel] Echec modele %s. Verifier artwork, ID et fichiers.",file);
            return 0;
        }
        format(file,sizeof file,"%s_f.dff",Names[k]);
        if(!AddSimpleModel(-1,BASE_MODEL,FIRST_FIXED-k,file,"noel.txd"))
        {
            printf("[Noel] Echec modele %s. Verifier artwork, ID et fichiers.",file);
            return 0;
        }
    }
    base=db_open(txtNoel15);
    if(!base || !SqlRun(txtNoel16)) return 0;
    new DBResult:r=db_query(base,txtNoel17);
    if(!r) return 0;
    new count=db_num_rows(r), bool:ok=true;
    for(new row=0;row<count;row++)
    {
        new i=db_get_field_int(r,0)-1,k=db_get_field_int(r,1);
        if(i<0 || i>=LIMIT_NOEL || k<0 || k>=sizeof Names) {ok=false;break;}
        if(!SpawnNoel(i,k,db_get_field_float(r,2),db_get_field_float(r,3),db_get_field_float(r,4),db_get_field_float(r,5),db_get_field_float(r,6),db_get_field_float(r,7))) {ok=false;break;}
        if(row+1<count) db_next_row(r);
    }
    db_free_result(r);
    if(!ok)
    {
        for(new i=0;i<LIMIT_NOEL;i++) RemoveNoel(i);
        print("[Noel] Chargement incomplet. Verifier la base et la limite d'objets.");
        return 0;
    }
    ready=true;
    printf("[Noel] %d decorations chargees.",count);
    return 1;
}
public OnFilterScriptExit()
{
    ready=false;
    for(new p=0;p<MAX_PLAYERS;p++) if(mode[p]) ResetNoel(p,1);
    for(new i=0;i<LIMIT_NOEL;i++) RemoveNoel(i);
    if(base) db_close(base);
    return 1;
}
public OnPlayerConnect(playerid)
{
    mode[playerid]=FREE_NOEL;
    target[playerid]=-1;
    return 1;
}
public OnPlayerDisconnect(playerid,reason)
{
    ResetNoel(playerid,0);
    return 1;
}
public OnPlayerDeath(playerid,killerid,reason)
{
    if(mode[playerid]) ResetNoel(playerid,1);
    return 1;
}
stock BeginNoel(p,i,action)
{
    if(i<0 || i>=LIMIT_NOEL || !obj[i]) return MSG(p,"Decoration introuvable.");
    if(owner[i]) return MSG(p,"Cette decoration est deja en cours de modification.");
    owner[i]=p+1;
    target[p]=i;
    if(action==PICK_DEL)
    {
        mode[p]=ASK_DEL;
        new text[150],Float:x,Float:y,Float:z;
        GetObjectPos(obj[i],x,y,z);
        format(text,sizeof text,"Supprimer %s #%d ?\nPosition %.2f / %.2f / %.2f",Names[kind[i]],i+1,x,y,z);
        if(!ShowPlayerDialog(p,D_CONFIRM,DIALOG_STYLE_MSGBOX,txtNoel1,text,txtNoel2,txtNoel3)) ResetNoel(p,0);
    }
    else
    {
        mode[p]=MOVING;
        if(!EditObject(p,obj[i])) return ResetNoel(p,0);
        MSG(p,"Deplace ou tourne la decoration. Disquette pour valider, Echap pour annuler.");
    }
    return 1;
}
stock AddNoel(p,k)
{
    if(k<0 || k>=sizeof Names) return MSG(p,"Modeles : 1 comete, 2 flocon, 3 sapin, 4 couronne, 5 aurore, 6 cascade, 7 zenith, 8 duo.");
    new Float:x,Float:y,Float:z,Float:a;
    GetPlayerPos(p,x,y,z);
    GetPlayerFacingAngle(p,a);
    for(new i=0;i<LIMIT_NOEL;i++) if(!obj[i])
    {
        if(!SpawnNoel(i,k,x-SPAWN_DIST*floatsin(a,degrees)-CenterX[k]*floatcos(a,degrees),y+SPAWN_DIST*floatcos(a,degrees)-CenterX[k]*floatsin(a,degrees),z,0.0,0.0,a)) return MSG(p,"Creation impossible. Verifie la limite des objets.");
        draft[i]=true;
        return BeginNoel(p,i,PICK_EDIT);
    }
    return MSG(p,"Limite du pack atteinte.");
}
stock PickNoel(p,action)
{
    mode[p]=action;
    target[p]=-1;
    MSG(p,"Clique au centre de la decoration ou utilise /noel cancel.");
    if(!SelectObject(p)) ResetNoel(p,0);
    return 1;
}
stock NumberNoel(const s[])
{
    if(!s[0] || strlen(s)>5) return -1;
    for(new j=0;s[j];j++) if(s[j]<'0' || s[j]>'9') return -1;
    return strval(s);
}
public OnPlayerCommandText(playerid,cmdtext[])
{
    if(strfind(cmdtext,"/noel",true)!=0 || (cmdtext[5] && cmdtext[5]!=' ')) return 0;
    new p=playerid;
    if(!Allowed(p)) return MSG(p,"Commande reservee aux administrateurs.");
    if(!ready) return MSG(p,"Pack indisponible. Verifie les logs du serveur.");
    new cmd[16],arg[32],j=5,n=0;
    while(cmdtext[j]==' ') j++;
    while(cmdtext[j] && cmdtext[j]!=' ' && n<15) cmd[n++]=cmdtext[j++];
    while(cmdtext[j]==' ') j++;
    if(cmdtext[j]) strmid(arg,cmdtext,j,strlen(cmdtext),sizeof arg);
    if(!strcmp(cmd,"cancel",true) && cmd[0]) return ResetNoel(p,1);
    if(mode[p]==PICK_DEL || mode[p]==PICK_EDIT) ResetNoel(p,1);
    if(mode[p]) return MSG(p,"Termine ton action ou utilise /noel cancel.");
    if(!cmd[0]) return ShowPlayerDialog(p,D_MENU,DIALOG_STYLE_LIST,txtNoel4,txtNoel5,txtNoel6,txtNoel7);
    if(!strcmp(cmd,"add",true))
    {
        if(!arg[0]) return ShowPlayerDialog(p,D_MODELS,DIALOG_STYLE_LIST,txtNoel8,txtNoel9,txtNoel10,txtNoel11);
        for(new k=0;k<sizeof Names;k++) if(!strcmp(arg,Names[k],true) || NumberNoel(arg)==k+1 || (arg[0]=='-' && NumberNoel(arg[1])==k-FIRST_MODEL)) return AddNoel(p,k);
        return MSG(p,"Utilise /noel add pour afficher les modeles.");
    }
    if(!strcmp(cmd,"edit",true) || !strcmp(cmd,"del",true))
    {
        new action=(!strcmp(cmd,"edit",true)) ? PICK_EDIT : PICK_DEL;
        if(arg[0]) return BeginNoel(p,NumberNoel(arg)-1,action);
        return PickNoel(p,action);
    }
    if(!strcmp(cmd,"anim",true)) return SwitchNoel(p);
    if(!strcmp(cmd,"list",true))
    {
        new line[96],Float:x,Float:y,Float:z,found;
        for(new i=0;i<LIMIT_NOEL;i++) if(obj[i] && !draft[i])
        {
            GetObjectPos(obj[i],x,y,z);
            if(!IsPlayerInRangeOfPoint(p,35.0,x,y,z)) continue;
            format(line,sizeof line,"#%d | %s | %.1f m",i+1,Names[kind[i]],GetPlayerDistanceFromPoint(p,x,y,z));
            MSG(p,line);
            found++;
        }
        if(!found) MSG(p,"Aucune decoration dans les 35 metres.");
        return 1;
    }
    return MSG(p,"/noel [add | edit | del | list | anim | cancel]");
}
public OnPlayerSelectObject(playerid,type,objectid,modelid,Float:fX,Float:fY,Float:fZ)
{
    new p=playerid,action=mode[p];
    if(action!=PICK_EDIT && action!=PICK_DEL) return 0;
    ResetNoel(p,1);
    if(!Allowed(p)) return 1;
    if(type==SELECT_OBJECT_GLOBAL_OBJECT)
    {
        for(new i=0;i<LIMIT_NOEL;i++) if(obj[i] && obj[i]==objectid)
            return BeginNoel(p,i,action);
    }
    return MSG(p,"Objet hors pack. Utilise /noel list pour retrouver les numeros.");
}
public OnPlayerEditObject(playerid,playerobject,objectid,response,Float:fX,Float:fY,Float:fZ,Float:fRotX,Float:fRotY,Float:fRotZ)
{
    new p=playerid,i=target[p];
    if(playerobject || mode[p]!=MOVING || i<0 || owner[i]!=p+1 || obj[i]!=objectid) return 0;
    if(!Allowed(p) || response==EDIT_RESPONSE_CANCEL) return ResetNoel(p,0);
    if(response!=EDIT_RESPONSE_FINAL) return 1;
    if(!(floatabs(fX)<20000.0 && floatabs(fY)<20000.0 && floatabs(fZ)<20000.0 && floatabs(fRotX)<36000.0 && floatabs(fRotY)<36000.0 && floatabs(fRotZ)<36000.0))
    {
        MSG(p,"Position ou rotation invalide.");
        return ResetNoel(p,0);
    }
    new sql[256];
    format(sql,sizeof sql,"INSERT OR REPLACE INTO decos(id,k,x,y,z,a,b,c) VALUES(%d,%d,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f)",i+1,kind[i],fX,fY,fZ,fRotX,fRotY,fRotZ);
    if(!SqlRun(sql))
    {
        MSG(p,"Erreur SQLite. Placement annule.");
        return ResetNoel(p,0);
    }
    SetObjectPos(objectid,fX,fY,fZ);
    SetObjectRot(objectid,fRotX,fRotY,fRotZ);
    draft[i]=false;
    format(sql,sizeof sql,"%s #%d sauvegardee.",Names[kind[i]],i+1);
    MSG(p,sql);
    return ResetNoel(p,0);
}
public OnDialogResponse(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid<D_MENU || dialogid>D_CONFIRM) return 0;
    new p=playerid;
    if(!ready || !Allowed(p)) return ResetNoel(p,1);
    if(dialogid==D_CONFIRM)
    {
        new i=target[p];
        if(mode[p]!=ASK_DEL || i<0 || owner[i]!=p+1) return 1;
        if(response)
        {
            new sql[80];
            format(sql,sizeof sql,"DELETE FROM decos WHERE id=%d",i+1);
            if(SqlRun(sql))
            {
                RemoveNoel(i);
                MSG(p,"Decoration supprimee.");
            }
            else MSG(p,"Erreur SQLite. Objet conserve.");
        }
        return ResetNoel(p,0);
    }
    if(mode[p]) return 1;
    if(dialogid==D_MODELS)
    {
        if(!response) return OnPlayerCommandText(p,txtNoel12);
        return AddNoel(p,listitem);
    }
    if(response) switch(listitem)
    {
        case 0: return OnPlayerCommandText(p,txtNoel13);
        case 1: return PickNoel(p,PICK_EDIT);
        case 2: return PickNoel(p,PICK_DEL);
        case 3: return OnPlayerCommandText(p,txtNoel14);
    }
    return 1;
}


