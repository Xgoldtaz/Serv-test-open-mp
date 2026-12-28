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
#define CASCADE 5
// Au plus 24 changements de materiau toutes les 200 ms (120 par seconde).
#define HD_BUDGET 24
#define ANIM_MS 200
new bool:animNoel=true;
new previousTint[LIMIT_NOEL][16],nextNoel,clockNoel;
new lastFlash[LIMIT_NOEL];

new const colorsNoel[] = {0xFF506DDB,0xFF638EFF,0xFF80B6FF,0xFFACDBFF,0xFFDAF5FF,0xFFFFFFFF};
#define DUO 7
new const glace[] = {0xFF659EB6,0xFF7DC0D9,0xFF96E1FA,0xFFB5EBFF,0xFFDAF8FF,0xFFFFFFFF};
new const orDuo[] = {0xFFCF7913,0xFFEE9419,0xFFFFA821,0xFFFFBE35,0xFFFFD661,0xFFFFF1AC};
new const sequenceNoel[40][21] = {
    {2,0,0,0,0,0,0,3,0,0,0,0,0,0,3,0,0,0,0,0,0},
    {3,0,0,0,0,0,0,4,1,0,0,0,0,0,4,0,0,0,0,0,0},
    {4,0,0,2,0,0,0,5,2,0,0,0,0,0,5,1,0,0,0,0,0},
    {5,0,0,3,0,0,1,4,3,0,0,0,0,0,4,2,0,0,0,0,0},
    {4,0,0,5,0,0,2,3,4,1,0,0,0,0,3,3,0,0,0,0,0},
    {3,1,0,3,0,0,4,2,5,2,0,0,0,0,2,4,0,0,0,0,0},
    {2,2,0,2,0,0,5,1,4,3,0,0,0,0,1,5,1,0,0,0,0},
    {1,3,0,0,0,0,4,0,3,4,1,0,0,0,0,4,2,0,0,0,0},
    {0,4,0,0,2,0,2,0,2,5,2,0,0,0,0,3,3,0,0,0,0},
    {0,5,0,0,3,0,1,0,1,4,3,0,0,0,0,2,4,0,0,0,0},
    {0,4,0,0,5,0,2,0,0,3,4,1,0,0,0,1,5,1,0,0,0},
    {0,3,1,0,3,0,4,0,0,2,5,2,0,0,0,0,4,2,0,1,0},
    {0,2,2,0,2,0,5,0,0,1,4,3,0,0,0,0,3,3,0,2,0},
    {0,1,3,0,0,0,4,0,0,0,3,4,1,0,0,0,2,4,0,3,0},
    {0,0,4,0,0,2,2,0,0,0,2,5,2,0,0,0,1,5,1,4,0},
    {0,0,5,0,0,3,1,0,0,0,1,4,3,0,0,0,0,4,2,5,0},
    {0,0,4,0,0,5,0,0,0,0,0,3,4,0,0,0,0,3,3,4,0},
    {0,0,3,0,0,3,0,0,0,0,0,2,5,1,0,0,0,2,4,3,0},
    {0,0,2,0,0,2,0,0,0,0,0,1,4,2,0,0,0,1,5,2,1},
    {0,0,1,0,0,0,0,0,0,0,0,0,3,3,0,0,0,0,4,1,2},
    {0,0,0,0,0,0,0,0,0,0,0,0,2,4,0,0,0,0,3,0,3},
    {1,1,1,1,1,1,1,0,0,0,0,0,1,5,0,0,0,0,2,0,4},
    {2,2,2,2,2,2,2,0,0,0,0,0,0,4,0,0,0,0,1,0,5},
    {4,4,4,4,4,4,2,0,0,0,0,0,1,3,0,0,0,0,0,0,4},
    {5,5,5,5,5,5,3,0,0,0,0,0,2,3,0,0,0,0,0,0,3},
    {4,4,4,4,4,4,4,0,0,0,0,1,3,4,0,0,0,0,0,0,2},
    {2,2,2,2,2,2,5,0,0,0,0,2,2,5,0,0,0,0,0,1,1},
    {2,2,2,2,2,2,4,0,0,0,1,3,1,4,1,1,1,1,1,2,2},
    {2,2,2,2,2,2,3,0,0,0,2,2,0,3,1,1,1,1,1,2,2},
    {3,3,3,3,3,3,2,0,0,1,3,1,0,2,2,2,2,2,2,3,3},
    {4,4,4,4,4,4,2,0,0,2,2,0,0,2,2,2,2,2,2,4,4},
    {5,5,5,5,5,5,1,0,1,3,1,0,0,1,3,3,3,3,3,5,5},
    {4,4,4,4,4,4,0,0,2,2,0,0,0,0,2,2,2,2,2,4,4},
    {3,3,3,3,3,3,0,1,3,1,0,0,0,0,2,2,2,2,2,3,3},
    {2,2,2,2,2,2,0,2,2,0,0,0,0,0,1,1,1,1,1,2,2},
    {2,2,2,2,2,2,0,3,1,0,0,0,0,0,1,1,1,1,1,2,2},
    {1,1,1,1,1,1,0,2,0,0,0,0,0,0,0,0,0,0,0,1,1},
    {0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0},
    {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
    {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}
};
#define AURORE 4
#define VEILLE 0xFF8C98AB
#define ARC_BASE 0xFF8BBED1
#define STAR_BASE 0xFF334557
#define WHITE_NOEL 0xFFFFFFFF
new lastA[LIMIT_NOEL],lastB[LIMIT_NOEL],timerA;
new tickNameA[]="AuroreTick";
forward AuroreTick();
#define BLEU 0xFF2457FF
#define CIEL 0xFF54BBFF
#define FLASH 0xFFD6FAFF
#define FIRST_MODEL (-18502)

enum { FREE_NOEL, PICK_EDIT, PICK_DEL, MOVING, ASK_DEL }
new const Names[][] = {"comete","flocon","sapin","couronne","aurore","cascade","zenith","duo"};
new DB:base, bool:ready, timerNoel;
new bool:visibleNoel[LIMIT_NOEL];
new obj[LIMIT_NOEL], kind[LIMIT_NOEL], owner[LIMIT_NOEL], bool:draft[LIMIT_NOEL];
new mode[MAX_PLAYERS], target[MAX_PLAYERS];
forward NoelTick();
new txtNoel0[] = "none";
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
new txtNoel18[] = "NoelTick";

stock Allowed(p) return IsPlayerAdmin(p);
stock SqlRun(sql[])
{
    new DBResult:r = db_query(base,sql);
    if (!r) return 0;
    db_free_result(r);
    return 1;
}
stock SpawnNoel(i,k,Float:x,Float:y,Float:z,Float:a,Float:b,Float:c)
{
    new o=CreateObject(FIRST_MODEL-k,x,y,z,a,b,c,120.0);
    if (o==INVALID_OBJECT_ID || !o) return 0;
    obj[i]=o; visibleNoel[i]=false;
    if(k==AURORE)
    {
        for(new m=8;m<=12;m++) SetObjectMaterial(o,m,-1,txtNoel0,txtNoel0,ARC_BASE);
        SetObjectMaterial(o,13,-1,txtNoel0,txtNoel0,STAR_BASE);
    }
    for(new h=0;h<16;h++) previousTint[i][h]=0;
    lastFlash[i]=-1;
    kind[i]=k; lastA[i]=0; lastB[i]=0; 
    for(new m=1;m<=7;m++) SetObjectMaterial(o,m,-1,txtNoel0,txtNoel0,k==DUO ? ((m>=6) ? orDuo[0] : glace[0]) : (k==AURORE ? VEILLE : BLEU));
    return 1;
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
        if(!AddSimpleModel(-1,19379,FIRST_MODEL-k,file,"noel.txd"))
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
    clockNoel=GetTickCount() & 0x7FFFFFFF;
    ready=true;
    timerA=SetTimer(tickNameA,ANIM_MS,true);
    timerNoel=SetTimer(txtNoel18,1000,true);
    printf("[Noel] %d decorations chargees.",count);
    return 1;
}
public OnFilterScriptExit()
{
    ready=false;
    if(timerA) KillTimer(timerA);
    if(timerNoel) KillTimer(timerNoel);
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
// Interpolation ARGB avec limitation globale du trafic par passage.
stock BlendNoel(a,b,t)
{
    new result;
    for(new shift=0;shift<32;shift+=8)
    {
        new x=(a>>>shift)&255,y=(b>>>shift)&255;
        result |= ((x*(100-t)+y*t+50)/100)<<shift;
    }
    return result;
}
new budget;
stock TintNoel(i,m,c)
{
    if(previousTint[i][m]==c || budget<=0) return 0;
    if(SetObjectMaterial(obj[i],m,-1,txtNoel0,txtNoel0,c))
        previousTint[i][m]=c;
    budget--;
    return 1;
}
stock ToneNoel(k,j,v)
{
    if(k==DUO) return (j>=5) ? orDuo[v] : glace[v];
    return colorsNoel[v];
}
stock PulseNoel(delta,width)
{
    new t=100-(delta<0 ? -delta : delta)*100/width;
    if(t<=0) return 0;
    return t*t*(300-2*t)/10000;
}
// Couleurs fixes, utilisees quand l'animation est coupee.
stock StaticNoel(i)
{
    new k=kind[i];
    for(new m=1;m<=7;m++)
        TintNoel(i,m,k>=CASCADE ? ToneNoel(k,m-1,3) : (k==AURORE ? WHITE_NOEL : CIEL));
    if(k==AURORE) for(new m=8;m<=13;m++) TintNoel(i,m,WHITE_NOEL);
    return 1;
}
// Paliers de 25 % : moins d'envois et pas de micro-variations.
stock StepNoel(x) return ((x+12)/25)*25;

public AuroreTick()
{
    budget=HD_BUDGET;
    new now=GetTickCount() & 0x7FFFFFFF;
    new ms=(now-clockNoel)&0x7FFFFFFF;
    if(ms>=24000) { clockNoel=(now-ms%24000)&0x7FFFFFFF; ms=ms%24000; }
    for(new scan=0;scan<LIMIT_NOEL;scan++)
    {
        new i=nextNoel;
        nextNoel=(nextNoel+1)%LIMIT_NOEL;
        if(!obj[i] || !visibleNoel[i]) continue;
        new k=kind[i];
        if(!animNoel) StaticNoel(i);
        else if(k>=CASCADE)
        {
            new f=(ms/ANIM_MS)%40,offset=(k-CASCADE)*7;
            for(new j=0;j<7;j++) TintNoel(i,j+1,ToneNoel(k,j,sequenceNoel[f][offset+j]));
        }
        else if(k==AURORE)
        {
            new t=ms%3000;
            if(lastFlash[i]!=ms/600)
            {
                new pool[7],n=0;
                for(new m=1;m<=7;m++) if(m!=lastA[i] && m!=lastB[i]) pool[n++]=m;
                new pick=random(n);
                lastA[i]=pool[pick];
                pool[pick]=pool[n-1];
                lastB[i]=(random(100)<45) ? pool[random(n-1)] : 0;
                lastFlash[i]=ms/600;
            }
            for(new m=1;m<=7;m++)
                TintNoel(i,m,(m==lastA[i] || m==lastB[i]) ? WHITE_NOEL : VEILLE);
            for(new j=0;j<5;j++)
                TintNoel(i,8+j,BlendNoel(ARC_BASE,WHITE_NOEL,StepNoel(PulseNoel(t-100-j*200,400))));
            new power=100;
            if(t<1000) power=0;
            else if(t<1600) power=(t-1000)*100/600;
            else if(t>2400) power=(3000-t)*100/600;
            TintNoel(i,13,BlendNoel(STAR_BASE,WHITE_NOEL,StepNoel(power)));
        }
        else
        {
            for(new j=0;j<7;j++)
            {
                new x=StepNoel(PulseNoel(ms%2400-200-j*240,410));
                TintNoel(i,j+1,x<50 ? BlendNoel(BLEU,CIEL,2*x) : BlendNoel(CIEL,FLASH,2*x-100));
            }
        }
        if(budget<14) break;
    }
    return 1;
}
public NoelTick()
{
    for(new i=0;i<LIMIT_NOEL;i++)
    {
        if(!obj[i]) continue;
        visibleNoel[i]=false;
        new Float:x,Float:y,Float:z;
        GetObjectPos(obj[i],x,y,z);
        for(new p=0;p<MAX_PLAYERS;p++)
        {
            if(IsPlayerConnected(p) && IsPlayerInRangeOfPoint(p,85.0,x,y,z))
            {
                visibleNoel[i]=true;
                break;
            }
        }
    }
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
        if(!SpawnNoel(i,k,x-3.5*floatsin(a,degrees),y+3.5*floatcos(a,degrees),z,0.0,0.0,a)) return MSG(p,"Creation impossible. Verifie la limite des objets.");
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
    if(!strcmp(cmd,"anim",true))
    {
        animNoel=!animNoel;
        if(animNoel) return MSG(p,"Animation activee.");
        return MSG(p,"Animation coupee : couleurs fixes.");
    }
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


