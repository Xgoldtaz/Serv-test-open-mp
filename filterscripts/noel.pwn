#define FILTERSCRIPT
#include <a_samp>
#if !defined AddSimpleModel
    native AddSimpleModel(virtualworld, baseid, newid, const dffname[], const txdname[]);
#endif

#define LIMIT_NOEL 200
// Decorations automatiques de noelmap : ce script n'en gere que les lumieres.
// Leurs numeros suivent les placements de /noel. Elles ne sont pas dans noel.db.
#define MAX_AUTO 1200
#define TOTAL_NOEL (LIMIT_NOEL+MAX_AUTO)
// Decorations automatiques eclairees en meme temps pour un joueur (sur MAX_LIT).
#define AUTO_LIT 32
// Une decoration automatique est refusee a moins de cette distance d'un placement /noel.
#define AUTO_GAP 5.0
#define D_MENU 28440
#define D_MODELS 28441
#define D_CONFIRM 28442
#define MSG(%0,%1) SendClientMessage(%0,0xC5E7FFFF,%1)
// Le modele de base transmet ses drapeaux d'affichage au modele personnalise.
// 19059 : objet opaque ordinaire, pour la structure.
// 19605 : transparence sans ecriture de profondeur, pour les lueurs.
#define BASE_MODEL 19059
#define BASE_LIGHT 19605
// Heures de jeu entre lesquelles les lumieres sont visibles (la plage passe minuit).
// Le script suit l'heure de chaque joueur : /jour et /nuit comptent donc aussi.
// Ne pas utiliser AddSimpleModelTimed : le jeu dessine alors les lumieres avant la
// structure, qui les recouvre.
#define NIGHT_ON 20
#define NIGHT_OFF 6
#define FIRST_MODEL (-18502)
#define FIRST_GLOW (-18700)
#define FIRST_LIGHT (-18530)
// Suite des numeros pour les chalets 19 a 24.
#define FIRST_LIGHT2 (-18800)
#define DECOR_MODEL2 (-18760)
#define GROUPS 8
#define GLOW 8
// Un joueur ne recoit les lumieres que la nuit, a moins de NEAR_DIST.
// Elles sont retirees au-dela de FAR_DIST.
#define NEAR_DIST 110.0
#define FAR_DIST 118.0
// Decorations eclairees en meme temps pour un joueur.
#define MAX_LIT 64
#define STEP_MS 125
#define STEP_BUDGET 80
// Un groupe eteint est range sous la carte, au-dela de la portee de ses halos.
#define HIDE_Z 75.0
new bool:animNoel=true;
// Lumieres propres a chaque joueur. litDeco : numero de decoration + 1, 0 si libre.
new lights[MAX_PLAYERS][MAX_LIT][GROUPS+1],shown[MAX_PLAYERS][MAX_LIT],litDeco[MAX_PLAYERS][MAX_LIT];
new litCount[MAX_PLAYERS],scanNoel[MAX_PLAYERS];
new moveCount;
new stepNoel,timerStep,timerNear;
new tickStep[]="LightTick",tickNear[]="NearTick";
forward LightTick();
forward NearTick();
new const GroupCount[] = {7,7,7,7,8,7,7,7,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,8,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4};
// Sequences : 40 pas de 125 ms, un bit par groupe de LED allume.
new const Steps[44][40] = {
    {1,1,3,7,14,14,28,56,112,112,96,64,0,1,1,3,7,14,14,28,56,112,112,96,64,0,1,3,7,15,31,63,127,127,127,127,127,120,96,0},
    {1,1,3,7,14,14,28,56,112,112,96,64,0,1,1,3,7,14,14,28,56,112,112,96,64,0,1,3,7,15,31,63,127,127,127,127,127,120,96,0},
    {1,1,3,7,14,14,28,56,112,112,96,64,0,1,1,3,7,14,14,28,56,112,112,96,64,0,1,3,7,15,31,63,127,127,127,127,127,120,96,0},
    {19,19,19,38,38,38,76,76,76,25,25,25,50,50,50,100,100,100,73,73,19,19,19,38,38,38,76,76,76,25,25,25,50,50,50,100,100,100,73,73},
    {64,65,65,67,198,134,140,152,176,240,96,96,96,96,224,160,160,160,128,192,64,65,65,67,198,134,140,152,176,240,96,96,96,96,224,160,160,160,128,192},
    {9,9,9,9,73,73,91,82,82,18,82,82,118,100,100,36,36,36,36,0,0,0,127,127,127,127,127,127,127,127,127,63,63,63,63,63,0,0,0,0},
    {1,1,3,3,3,7,6,6,14,12,12,28,24,24,56,48,48,48,96,96,96,64,64,64,96,96,112,80,88,72,76,4,6,2,3,1,1,0,0,0},
    {1,1,1,3,3,3,2,6,6,6,4,12,44,44,40,56,56,56,48,80,80,80,64,64,64,64,0,96,96,127,127,127,127,127,96,96,0,0,0,0},
    {33,33,1,3,67,71,7,14,46,60,28,24,88,208,144,129,33,33,3,3,71,71,14,14,60,60,24,24,80,80,159,159,191,191,159,159,223,64,0,0},
    {225,225,193,193,195,131,131,135,6,6,30,30,28,28,60,56,56,120,96,96,225,225,193,193,195,131,131,135,6,6,30,30,28,28,60,56,56,120,96,96},
    {33,33,163,163,39,71,78,78,92,92,184,184,48,48,32,64,65,65,195,195,39,39,46,46,60,92,216,216,80,80,32,32,127,127,255,255,127,127,127,127},
    {65,65,65,67,67,135,135,142,142,156,92,92,120,120,112,176,160,160,128,128,65,65,65,67,67,135,135,142,142,156,92,92,120,120,112,176,160,160,128,128},
    {64,64,64,193,193,195,67,71,71,15,14,14,28,156,184,184,48,48,48,32,64,64,64,193,193,195,67,71,71,15,14,14,28,156,184,184,48,48,48,32},
    {127,127,127,191,191,255,255,127,127,191,191,191,127,127,127,191,191,255,255,127,126,190,189,189,123,123,119,183,175,239,223,95,127,191,191,191,127,127,127,191},
    {161,161,163,195,199,206,174,188,184,216,208,208,161,161,163,67,71,78,46,60,184,216,208,208,255,191,191,223,223,223,255,191,191,223,223,95,127,63,63,95},
    {127,127,127,191,191,255,255,127,127,191,191,191,127,127,127,191,191,255,255,127,126,190,189,189,123,123,119,183,175,239,223,95,127,191,191,191,127,127,127,191},
    {127,127,127,191,191,255,255,127,127,191,191,191,127,127,127,191,191,255,255,127,126,190,189,189,123,123,119,183,175,239,223,95,127,191,191,191,127,127,127,191},
    {142,174,174,173,237,237,75,91,222,158,158,189,189,181,115,115,214,214,214,149,141,173,43,43,238,238,206,221,221,157,27,59,191,183,242,245,215,215,82,21},
    {190,174,174,238,237,237,77,75,219,155,190,190,190,246,117,117,213,211,211,147,190,174,46,110,237,237,205,203,219,155,62,62,190,246,245,245,213,211,83,19},
    {190,174,174,174,190,190,126,117,245,245,253,205,205,205,91,91,219,147,147,147,190,174,46,46,190,190,254,245,245,245,125,77,205,205,219,219,219,147,19,19},
    {190,174,173,237,251,214,86,21,189,171,174,238,253,213,83,22,190,173,173,235,254,214,85,21,187,174,174,237,253,211,86,22,189,173,171,238,254,213,85,19},
    {190,174,174,174,174,174,110,109,253,253,253,221,221,213,83,83,211,147,147,147,190,174,46,46,174,174,238,237,253,253,125,93,221,213,211,211,211,147,19,19},
    {190,174,174,237,253,251,91,86,214,149,189,173,171,235,126,126,221,213,211,147,190,174,46,109,253,251,219,214,214,149,61,45,171,235,254,254,221,213,83,19},
    {190,174,174,238,238,237,77,77,221,155,187,187,187,243,118,118,214,214,213,149,189,173,45,107,235,235,203,206,222,158,62,62,189,245,245,245,211,211,83,19},
    {14,14,14,14,14,13,13,13,13,13,11,11,11,11,11,7,7,7,7,7,14,14,14,14,14,13,13,13,13,13,11,11,11,11,11,7,7,7,7,7},
    {14,14,14,14,14,13,13,13,13,13,11,11,11,11,11,7,7,7,7,7,14,14,14,14,14,13,13,13,13,13,11,11,11,11,11,7,7,7,7,7},
    {3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9},
    {14,14,14,14,14,13,13,13,13,13,11,11,11,11,11,7,7,7,7,7,14,14,14,14,14,13,13,13,13,13,11,11,11,11,11,7,7,7,7,7},
    {14,14,13,13,11,11,7,7,14,14,13,13,11,11,7,7,14,14,13,13,11,11,7,7,14,14,13,13,11,11,7,7,14,14,13,13,11,11,7,7},
    {3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9},
    {14,14,14,14,14,13,13,13,13,13,11,11,11,11,11,7,7,7,7,7,14,14,14,14,14,13,13,13,13,13,11,11,11,11,11,7,7,7,7,7},
    {10,10,10,10,5,5,5,5,10,10,10,10,5,5,5,5,10,15,15,15,5,5,5,5,10,10,10,10,5,5,5,5,10,10,10,10,5,15,15,15},
    {1,1,1,1,1,3,3,3,3,3,7,7,7,7,7,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,5,5,5,5,5,10,10,10,10,10},
    {14,14,14,14,14,13,13,13,13,13,11,11,11,11,11,7,7,7,7,7,14,14,14,14,14,13,13,13,13,13,11,11,11,11,11,7,7,7,7,7},
    {1,1,1,1,1,3,3,3,3,3,7,7,7,7,7,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,5,5,5,5,5,10,10,10,10,10},
    {3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9},
    {3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9},
    {3,3,3,3,3,6,6,6,6,6,12,12,12,12,12,9,9,9,9,9,3,3,3,3,3,6,6,6,6,6,12,12,12,12,12,9,9,9,9,9},
    {14,14,14,14,14,13,13,13,13,13,11,11,11,11,11,7,7,7,7,7,14,14,14,14,14,13,13,13,13,13,11,11,11,11,11,7,7,7,7,7},
    {3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9,3,3,6,6,12,12,9,9},
    {14,14,14,14,14,13,13,13,13,13,11,11,11,11,11,7,7,7,7,7,14,14,14,14,14,13,13,13,13,13,11,11,11,11,11,7,7,7,7,7},
    {14,14,13,13,11,11,7,7,14,14,13,13,11,11,7,7,14,14,13,13,11,11,7,7,14,14,13,13,11,11,7,7,14,14,13,13,11,11,7,7},
    {14,14,14,14,14,13,13,13,13,13,11,11,11,11,11,7,7,7,7,7,14,14,14,14,14,13,13,13,13,13,11,11,11,11,11,7,7,7,7,7},
    {1,1,1,1,1,3,3,3,3,3,7,7,7,7,7,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,5,5,5,5,5,10,10,10,10,10}
};

enum { FREE_NOEL, PICK_EDIT, PICK_DEL, MOVING, ASK_DEL }
new const Names[][] = {"comete","flocon","sapin","couronne","aurore","cascade","zenith","duo","astrale","polaire","royale","boreale","filante","voute30","marche","voute10","voute20","chalet","vinchaud","bijoux","crepes","bougies","jouets","fromages","bonhomme","perenoel","traineau","renne","grandsapin","sapinled","cadeaux","cadeauled","bouleled","renneled","etoileled","cassenoisette","sucres","boitelettres","pingouins","train","lutin","bouleneige","reverbere","lettresnoel"};
// Milieu de chaque modele sur son axe X, pour le centrer devant le joueur.
new const Float:CenterX[] = {-0.51,-0.94,-0.94,-0.94,-0.59,-0.65,-0.65,0.60,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0};
// Distance devant le joueur et hauteur a l'apparition. Les modeles 9 a 14, 16 et 17
// passent au-dessus de la rue. L'arche (17) et les suivants (18 a 44) sont poses au sol.
new const Float:SpawnDist[] = {6.0,6.0,6.0,6.0,6.0,6.0,6.0,6.0,12.0,12.0,12.0,12.0,12.0,22.0,9.0,12.0,17.0,8.5,8.5,8.5,8.5,8.5,8.5,8.5,4.4,4.1,4.6,4.1,5.4,4.9,4.9,4.9,5.7,3.8,4.2,3.9,4.1,4.0,4.8,5.7,4.2,4.8,4.0,5.9};
new const Float:SpawnUp[] = {0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,4.5,4.5,4.5,4.5,4.5,4.5,-1.0,4.5,4.5,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0};
// Ordre du menu. Les numeros internes, enregistres dans noel.db, ne changent pas.
new const MenuOrder[] = {0,1,2,3,4,5,6,7,8,9,10,11,12,15,16,13,14,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43};
// Collision renforcee de l'arche : des piliers SA-MP d'origine, invisibles,
// en plus de la collision contenue dans les modeles.
#define ARCHE 14
#define SOLIDS 20
#define SOLID_MODEL 18762
new solid[LIMIT_NOEL][SOLIDS],bool:solidOn[LIMIT_NOEL];
// Chalets (17 et suivants) : le decor fin est un second modele. La fumee de cheminee
// est un objet du jeu (18736, vapeur). Mettre SMOKE_MODEL a 0 pour la retirer ;
// SMOKE_DOWN la descend ou la monte, car elle sort au-dessus de sa position.
#define CHALET 17
#define AUSOL 24
#define DECOR_MODEL (-18690)
#define SMOKE_MODEL 18736
#define SMOKE_DOWN 1.45
// Sommet de cheminee de chaque chalet (0 en hauteur : pas de cheminee).
new const Float:SmokePos[][3] = {
    {1.55,0.95,5.05},
    {-1.30,0.90,5.36},
    {0.00,0.00,0.00},
    {1.40,0.90,4.66},
    {-1.10,0.95,5.41},
    {1.50,0.75,4.31},
    {-1.50,0.80,4.58}
};
// x, y, z, rx, ry, rz par rapport a l'arche. Pilier : 1 x 1 x 5 m, centre au milieu.
new const Float:SolidPos[SOLIDS][6] = {
    {-3.878,0.100,2.200,0.000,-10.500,22.500},
    {-4.020,0.242,2.200,0.000,-10.500,67.500},
    {-4.220,0.242,2.200,0.000,-10.500,112.500},
    {-4.362,0.100,2.200,0.000,-10.500,157.500},
    {-4.362,-0.100,2.200,0.000,-10.500,202.500},
    {-4.220,-0.242,2.200,0.000,-10.500,247.500},
    {-4.020,-0.242,2.200,0.000,-10.500,292.500},
    {-3.878,-0.100,2.200,0.000,-10.500,337.500},
    {4.362,0.100,2.200,0.000,-10.500,22.500},
    {4.220,0.242,2.200,0.000,-10.500,67.500},
    {4.020,0.242,2.200,0.000,-10.500,112.500},
    {3.878,0.100,2.200,0.000,-10.500,157.500},
    {3.878,-0.100,2.200,0.000,-10.500,202.500},
    {4.020,-0.242,2.200,0.000,-10.500,247.500},
    {4.220,-0.242,2.200,0.000,-10.500,292.500},
    {4.362,-0.100,2.200,0.000,-10.500,337.500},
    {-1.600,0.000,5.720,0.000,90.000,0.000},
    {1.600,0.000,5.720,0.000,90.000,0.000},
    {-2.350,0.000,5.100,0.000,64.000,0.000},
    {2.350,0.000,5.100,0.000,116.000,0.000}
};
new DB:base, bool:ready;
new Float:autoPos[MAX_AUTO][6], autoCount;
new obj[LIMIT_NOEL], kind[TOTAL_NOEL], owner[LIMIT_NOEL], bool:draft[LIMIT_NOEL];
new mode[MAX_PLAYERS], target[MAX_PLAYERS];
new txtNoel1[] = "Noel | Suppression";
new txtNoel2[] = "Supprimer";
new txtNoel3[] = "Annuler";
new txtNoel4[] = "Noel | Decorations";
new txtNoel5[] = "Ajouter\nModifier\nSupprimer\nLister les decorations proches";
new txtNoel6[] = "Choisir";
new txtNoel7[] = "Fermer";
new txtNoel8[] = "Noel | Modeles";
new txtNoel9[] = "1. Comete\n2. Flocon\n3. Sapin\n4. Couronne\n5. Aurore\n6. Cascade\n7. Zenith\n8. Duo\n9. Astrale\n10. Polaire\n11. Royale\n12. Boreale\n13. Filante\n14. Voute 10m\n15. Voute 20m\n16. Voute 30m\n17. Marche de Noel\n18. Chalet de Noel\n19. Chalet vin chaud\n20. Chalet bijoux artisanaux\n21. Chalet crepes et gaufres\n22. Chalet bougies\n23. Chalet jouets en bois\n24. Chalet fromages et raclette\n25. Bonhomme de neige\n26. Pere Noel\n27. Traineau du Pere Noel\n28. Renne\n29. Grand sapin decore\n30. Sapin lumineux LED\n31. Pile de cadeaux\n32. Cadeau geant lumineux\n33. Boule geante lumineuse\n34. Renne lumineux LED\n35. Etoile geante lumineuse\n36. Casse-noisette geant\n37. Sucres d'orge geants\n38. Boite aux lettres du Pere Noel\n39. Famille de pingouins\n40. Petit train de Noel\n41. Lutin et ses cadeaux\n42. Boule a neige geante\n43. Reverbere de Noel\n44. Lettres lumineuses NOEL";
new txtNoel10[] = "Placer";
new txtNoel11[] = "Retour";
new txtNoel12[] = "/noel";
new txtNoel13[] = "/noel add";
new txtNoel14[] = "/noel list";
new txtNoel15[] = "noel.db";
new txtNoel16[] = "CREATE TABLE IF NOT EXISTS decos(id INTEGER PRIMARY KEY,k INTEGER,x REAL,y REAL,z REAL,a REAL,b REAL,c REAL)";
new txtNoel17[] = "SELECT id,k,x,y,z,a,b,c FROM decos ORDER BY id";

// 0 : tous les joueurs peuvent utiliser /noel. 1 : admins RCON seulement.
#define ADMIN_ONLY 0
stock Allowed(p)
{
    #if ADMIN_ONLY != 0
        return IsPlayerAdmin(p);
    #else
        return IsPlayerConnected(p);
    #endif
}
stock SqlRun(sql[])
{
    new DBResult:r = db_query(base,sql);
    if (!r) return 0;
    db_free_result(r);
    return 1;
}
// Aucun SetObjectMaterial sur nos modeles : changer une couleur retire l'eclairage
// integre au modele et le rend noir. Les LED allumees sont des objets a part.
// Decorations au sol (24 et suivantes) : numeros a part, textures decos.txd.
#define FIRST_SOL (-18900)
#define FIRST_SOL_GLOW (-18930)
#define FIRST_SOL_LIGHT (-19000)
stock BodyModel(k)
{
    return (k>=AUSOL) ? FIRST_SOL-(k-AUSOL) : FIRST_MODEL-k;
}
stock GlowModel(k)
{
    return (k>=AUSOL) ? FIRST_SOL_GLOW-(k-AUSOL) : FIRST_GLOW-k;
}
stock LightModel(k,g)
{
    if(k>=AUSOL) return FIRST_SOL_LIGHT-(k-AUSOL)*GROUPS-g;
    if(k<=CHALET) return FIRST_LIGHT-k*GROUPS-g;
    return FIRST_LIGHT2-(k-CHALET-1)*GROUPS-g;
}
stock DecorModel(k)
{
    return (k==CHALET) ? DECOR_MODEL : DECOR_MODEL2-(k-CHALET-1);
}
// Position et rotation d'une decoration, placee avec /noel ou automatique.
stock PosNoel(i,&Float:x,&Float:y,&Float:z)
{
    if(i<LIMIT_NOEL) return GetObjectPos(obj[i],x,y,z);
    x=autoPos[i-LIMIT_NOEL][0]; y=autoPos[i-LIMIT_NOEL][1]; z=autoPos[i-LIMIT_NOEL][2];
    return 1;
}
stock RotNoel(i,&Float:a,&Float:b,&Float:c)
{
    if(i<LIMIT_NOEL) return GetObjectRot(obj[i],a,b,c);
    a=autoPos[i-LIMIT_NOEL][3]; b=autoPos[i-LIMIT_NOEL][4]; c=autoPos[i-LIMIT_NOEL][5];
    return 1;
}
// Appelees par noelmap avec CallRemoteFunction.
forward NoelAutoAdd(k,Float:x,Float:y,Float:z,Float:a,Float:b,Float:c);
public NoelAutoAdd(k,Float:x,Float:y,Float:z,Float:a,Float:b,Float:c)
{
    if(!ready || k<0 || k>=sizeof Names || autoCount>=MAX_AUTO) return 0;
    new Float:u,Float:v,Float:w;
    for(new i=0;i<LIMIT_NOEL;i++) if(obj[i])
    {
        GetObjectPos(obj[i],u,v,w);
        if(floatabs(u-x)<AUTO_GAP && floatabs(v-y)<AUTO_GAP && floatabs(w-z)<AUTO_GAP*2.0) return 0;
    }
    kind[LIMIT_NOEL+autoCount]=k;
    autoPos[autoCount][0]=x; autoPos[autoCount][1]=y; autoPos[autoCount][2]=z;
    autoPos[autoCount][3]=a; autoPos[autoCount][4]=b; autoPos[autoCount][5]=c;
    return ++autoCount;
}
forward NoelAutoClear();
public NoelAutoClear()
{
    for(new p=0;p<MAX_PLAYERS;p++)
    {
        if(!litCount[p]) continue;
        for(new s=0;s<MAX_LIT;s++) if(litDeco[p][s]>LIMIT_NOEL) SlotOff(p,s);
    }
    autoCount=0;
    return 1;
}
// Nombre de decorations automatiques, plus 1 (0 = noel absent).
forward NoelAutoCount();
public NoelAutoCount() return ready ? autoCount+1 : 0;
stock SpawnNoel(i,k,Float:x,Float:y,Float:z,Float:a,Float:b,Float:c)
{
    new o=CreateObject(BodyModel(k),x,y,z,a,b,c,120.0);
    if (o==INVALID_OBJECT_ID || !o) return 0;
    obj[i]=o;
    kind[i]=k;
    return 1;
}
// Groupes allumes au pas courant. Chaque decoration est un peu decalee.
stock MaskNoel(i)
{
    if(!animNoel) return 0xFF;
    return Steps[kind[i]][(stepNoel+i*7)%40];
}
stock bool:NightNoel(p)
{
    new hour,minute;
    GetPlayerTime(p,hour,minute);
    return (hour>=NIGHT_ON || hour<NIGHT_OFF);
}
// Eteint l'emplacement s du joueur p.
stock SlotOff(p,s)
{
    if(!litDeco[p][s]) return 0;
    for(new g=0;g<=GROUPS;g++)
    {
        if(lights[p][s][g]) DestroyPlayerObject(p,lights[p][s][g]);
        lights[p][s][g]=0;
    }
    litDeco[p][s]=0;
    shown[p][s]=0;
    litCount[p]--;
    return 1;
}
stock PlayerOff(p)
{
    for(new s=0;s<MAX_LIT && litCount[p]>0;s++) SlotOff(p,s);
    return 1;
}
// Eteint une decoration chez tous les joueurs.
stock LightsOff(i)
{
    for(new p=0;p<MAX_PLAYERS;p++)
    {
        if(!litCount[p]) continue;
        for(new s=0;s<MAX_LIT;s++) if(litDeco[p][s]==i+1) SlotOff(p,s);
    }
    return 1;
}
stock LightsOn(p,i)
{
    new s=0;
    while(s<MAX_LIT && litDeco[p][s]) s++;
    if(s>=MAX_LIT) return 0;
    new Float:x,Float:y,Float:z,Float:a,Float:b,Float:c,k=kind[i];
    PosNoel(i,x,y,z);
    RotNoel(i,a,b,c);
    litDeco[p][s]=i+1;
    litCount[p]++;
    shown[p][s]=MaskNoel(i);
    for(new g=0;g<=GROUPS;g++)
    {
        lights[p][s][g]=0;
        if(g!=GLOW && g>=GroupCount[k]) continue;
        new model=(g==GLOW) ? GlowModel(k) : LightModel(k,g);
        new bool:on=(g==GLOW || ((shown[p][s]>>g)&1));
        new o=CreatePlayerObject(p,model,x,y,on ? z : z-HIDE_Z,a,b,c,120.0);
        if(o==INVALID_OBJECT_ID || !o)
        {
            SlotOff(p,s);
            return 0;
        }
        lights[p][s][g]=o;
    }
    return 1;
}
stock SolidOff(i)
{
    if(!solidOn[i]) return 0;
    for(new n=0;n<SOLIDS;n++)
    {
        if(solid[i][n]) DestroyObject(solid[i][n]);
        solid[i][n]=0;
    }
    solidOn[i]=false;
    return 1;
}
// Matrice de rotation d'un objet, dans l'ordre Z, X, Y utilise par le jeu.
stock MatrixNoel(Float:a,Float:b,Float:c,Float:m[9])
{
    new Float:sx=floatsin(a,degrees),Float:cx=floatcos(a,degrees);
    new Float:sy=floatsin(b,degrees),Float:cy=floatcos(b,degrees);
    new Float:sz=floatsin(c,degrees),Float:cz=floatcos(c,degrees);
    m[0]=cy*cz-sx*sy*sz; m[1]=-cx*sz; m[2]=sy*cz+sx*cy*sz;
    m[3]=cy*sz+sx*sy*cz; m[4]=cx*cz;  m[5]=sy*sz-sx*cy*cz;
    m[6]=-cx*sy;         m[7]=sx;     m[8]=cx*cy;
}
stock SolidNoel(i)
{
    if(solidOn[i] || (kind[i]!=ARCHE && (kind[i]<CHALET || kind[i]>=AUSOL))) return 0;
    new Float:x,Float:y,Float:z,Float:a,Float:b,Float:c,Float:m[9],Float:q[9],Float:r[9];
    GetObjectPos(obj[i],x,y,z);
    GetObjectRot(obj[i],a,b,c);
    MatrixNoel(a,b,c,m);
    solidOn[i]=true;
    if(kind[i]>=CHALET)
    {
        new o=CreateObject(DecorModel(kind[i]),x,y,z,a,b,c,120.0);
        if(o==INVALID_OBJECT_ID || !o) print("[Noel] Decor du chalet absent. Verifier la limite d'objets.");
        else solid[i][0]=o;
        #if SMOKE_MODEL != 0
        new n=kind[i]-CHALET;
        new Float:u=SmokePos[n][0],Float:v=SmokePos[n][1],Float:w=SmokePos[n][2]-SMOKE_DOWN;
        if(SmokePos[n][2]>0.0)
        {
            o=CreateObject(SMOKE_MODEL,x+m[0]*u+m[1]*v+m[2]*w,y+m[3]*u+m[4]*v+m[5]*w,z+m[6]*u+m[7]*v+m[8]*w,a,b,c,120.0);
            if(o!=INVALID_OBJECT_ID && o) solid[i][1]=o;
        }
        #endif
        return 1;
    }
    for(new n=0;n<SOLIDS;n++)
    {
        new Float:u=SolidPos[n][0],Float:v=SolidPos[n][1],Float:w=SolidPos[n][2];
        MatrixNoel(SolidPos[n][3],SolidPos[n][4],SolidPos[n][5],q);
        for(new l=0;l<3;l++) for(new k=0;k<3;k++) r[l*3+k]=m[l*3]*q[k]+m[l*3+1]*q[3+k]+m[l*3+2]*q[6+k];
        new Float:t=r[7];
        if(t>1.0) t=1.0;
        if(t<-1.0) t=-1.0;
        new o=CreateObject(SOLID_MODEL,x+m[0]*u+m[1]*v+m[2]*w,y+m[3]*u+m[4]*v+m[5]*w,z+m[6]*u+m[7]*v+m[8]*w,asin(t),atan2(-r[6],r[8]),atan2(-r[1],r[4]),150.0);
        if(o==INVALID_OBJECT_ID || !o)
        {
            print("[Noel] Collision de l'arche incomplete. Verifier la limite d'objets.");
            solid[i][n]=0;
            continue;
        }
        SetObjectMaterial(o,0,19297,"matlights","invisible",0);
        solid[i][n]=o;
    }
    return 1;
}
public LightTick()
{
    stepNoel=(stepNoel+1)%40;
    for(new p=0;p<MAX_PLAYERS;p++) if(litCount[p]) PlayerStep(p);
    return 1;
}
stock PlayerStep(p)
{
    new budget=STEP_BUDGET;
    for(new n=0;n<MAX_LIT && budget>0;n++)
    {
        new s=scanNoel[p];
        scanNoel[p]=(s+1)%MAX_LIT;
        if(!litDeco[p][s]) continue;
        new i=litDeco[p][s]-1,mask=MaskNoel(i),diff=mask^shown[p][s],up=diff&mask,down=diff&shown[p][s];
        if(!diff) continue;
        new Float:x,Float:y,Float:z;
        PosNoel(i,x,y,z);
        // Allumer avant d'eteindre, pour ne jamais laisser de trou noir.
        for(new g=0;g<GROUPS;g++) if(((up>>g)&1) && lights[p][s][g]) { SetPlayerObjectPos(p,lights[p][s][g],x,y,z); budget--; }
        for(new g=0;g<GROUPS;g++) if(((down>>g)&1) && lights[p][s][g]) { SetPlayerObjectPos(p,lights[p][s][g],x,y,z-HIDE_Z); budget--; }
        shown[p][s]=mask;
        moveCount++;
    }
    return 1;
}
stock bool:MovedNoel(i) return (i<LIMIT_NOEL && owner[i] && mode[owner[i]-1]==MOVING);
public NearTick()
{
    for(new i=0;i<LIMIT_NOEL;i++)
    {
        if(!obj[i]) continue;
        if(MovedNoel(i)) SolidOff(i);
        else SolidNoel(i);
    }
    for(new p=0;p<MAX_PLAYERS;p++)
    {
        if(!IsPlayerConnected(p)) continue;
        if(GetPlayerState(p)==PLAYER_STATE_NONE || !NightNoel(p))
        {
            PlayerOff(p);
            continue;
        }
        new Float:x,Float:y,Float:z,autoLit;
        static bool:has[TOTAL_NOEL];
        for(new i=0;i<TOTAL_NOEL;i++) has[i]=false;
        for(new s=0;s<MAX_LIT;s++)
        {
            if(!litDeco[p][s]) continue;
            new i=litDeco[p][s]-1;
            PosNoel(i,x,y,z);
            if(MovedNoel(i) || !IsPlayerInRangeOfPoint(p,FAR_DIST,x,y,z)) SlotOff(p,s);
            else { has[i]=true; if(i>=LIMIT_NOEL) autoLit++; }
        }
        for(new i=0;i<LIMIT_NOEL && litCount[p]<MAX_LIT;i++)
        {
            if(!obj[i] || has[i] || MovedNoel(i)) continue;
            PosNoel(i,x,y,z);
            if(IsPlayerInRangeOfPoint(p,NEAR_DIST,x,y,z) && !LightsOn(p,i)) break;
        }
        for(new i=LIMIT_NOEL;i<LIMIT_NOEL+autoCount && autoLit<AUTO_LIT && litCount[p]<MAX_LIT;i++)
        {
            if(has[i]) continue;
            PosNoel(i,x,y,z);
            if(!IsPlayerInRangeOfPoint(p,NEAR_DIST,x,y,z)) continue;
            if(!LightsOn(p,i)) break;
            autoLit++;
        }
    }
    return 1;
}
stock SwitchNoel(p)
{
    animNoel=!animNoel;
    if(animNoel) return MSG(p,"Animation activee.");
    return MSG(p,"Animation coupee : toutes les LED restent allumees.");
}
stock RemoveNoel(i)
{
    LightsOff(i);
    SolidOff(i);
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

stock LoadNoel(baseid,id,const file[],const txd[]="noel.txd")
{
    if(AddSimpleModel(-1,baseid,id,file,txd)) return 1;
    printf("[Noel] Echec modele %s. Verifier artwork, ID et fichiers.",file);
    return 0;
}
public OnFilterScriptInit()
{
    new file[32],txd[16];
    for(new k=0;k<sizeof Names;k++)
    {
        format(txd,sizeof txd,"%s",(k>=AUSOL) ? ("decos.txd") : (k>=CHALET) ? ("chalet.txd") : ("noel.txd"));
        format(file,sizeof file,"%s.dff",Names[k]);
        if(!LoadNoel(BASE_MODEL,BodyModel(k),file,txd)) return 0;
        if(k>=CHALET && k<AUSOL)
        {
            format(file,sizeof file,"%s_d.dff",Names[k]);
            if(!LoadNoel(BASE_MODEL,DecorModel(k),file,txd)) return 0;
        }
        format(file,sizeof file,"%s_g.dff",Names[k]);
        if(!LoadNoel(BASE_LIGHT,GlowModel(k),file)) return 0;
        for(new g=0;g<GroupCount[k];g++)
        {
            format(file,sizeof file,"%s_%d.dff",Names[k],g);
            if(!LoadNoel(BASE_LIGHT,LightModel(k,g),file)) return 0;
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
    timerStep=SetTimer(tickStep,STEP_MS,true);
    timerNear=SetTimer(tickNear,1000,true);
    printf("[Noel] %d decorations chargees.",count);
    return 1;
}
public OnFilterScriptExit()
{
    ready=false;
    if(timerStep) KillTimer(timerStep);
    if(timerNear) KillTimer(timerNear);
    for(new p=0;p<MAX_PLAYERS;p++) if(mode[p]) ResetNoel(p,1);
    for(new p=0;p<MAX_PLAYERS;p++) if(litCount[p]) PlayerOff(p);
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
    PlayerOff(playerid);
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
        LightsOff(i);
        SolidOff(i);
        if(!EditObject(p,obj[i])) return ResetNoel(p,0);
        MSG(p,"Deplace ou tourne la decoration. Disquette pour valider, Echap pour annuler.");
    }
    return 1;
}
stock AddNoel(p,k)
{
    if(k<0 || k>=sizeof Names) return MSG(p,"Modele inconnu. Utilise un numero de 1 a 44 ou /noel add pour voir la liste.");
    new Float:x,Float:y,Float:z,Float:a;
    GetPlayerPos(p,x,y,z);
    GetPlayerFacingAngle(p,a);
    for(new i=0;i<LIMIT_NOEL;i++) if(!obj[i])
    {
        if(!SpawnNoel(i,k,x-SpawnDist[k]*floatsin(a,degrees)-CenterX[k]*floatcos(a,degrees),y+SpawnDist[k]*floatcos(a,degrees)-CenterX[k]*floatsin(a,degrees),z+SpawnUp[k],0.0,0.0,a)) return MSG(p,"Creation impossible. Verifie la limite des objets.");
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
// Numero affiche dans le menu pour un modele interne.
stock PlaceNoel(k)
{
    for(new n=0;n<sizeof MenuOrder;n++) if(MenuOrder[n]==k) return n+1;
    return 0;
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
        for(new k=0;k<sizeof Names;k++) if(!strcmp(arg,Names[k],true) || NumberNoel(arg)==PlaceNoel(k) || (arg[0]=='-' && NumberNoel(arg[1])==-BodyModel(k))) return AddNoel(p,k);
        return MSG(p,"Utilise /noel add pour afficher les modeles.");
    }
    if(!strcmp(cmd,"edit",true) || !strcmp(cmd,"del",true))
    {
        new action=(!strcmp(cmd,"edit",true)) ? PICK_EDIT : PICK_DEL;
        if(arg[0]) return BeginNoel(p,NumberNoel(arg)-1,action);
        return PickNoel(p,action);
    }
    if(!strcmp(cmd,"anim",true)) return SwitchNoel(p);
    if(!strcmp(cmd,"etat",true))
    {
        new line[144],hour,minute;
        GetPlayerTime(p,hour,minute);
        format(line,sizeof line,"Ton heure : %02d:%02d, lumieres %s (%dh a %dh)",hour,minute,NightNoel(p) ? ("visibles") : ("eteintes"),NIGHT_ON,NIGHT_OFF);
        MSG(p,line);
        format(line,sizeof line,"Animation %s | decorations allumees : %d | pas %d/40 | changements envoyes : %d",animNoel ? ("active") : ("coupee"),litCount[p],stepNoel,moveCount);
        return MSG(p,line);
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
    return MSG(p,"/noel [add | edit | del | list | anim | etat | cancel]");
}
public OnPlayerSelectObject(playerid,type,objectid,modelid,Float:fX,Float:fY,Float:fZ)
{
    new p=playerid,action=mode[p];
    if(action!=PICK_EDIT && action!=PICK_DEL) return 0;
    ResetNoel(p,1);
    if(!Allowed(p)) return 1;
    if(type==SELECT_OBJECT_PLAYER_OBJECT)
    {
        for(new s=0;s<MAX_LIT;s++) if(litDeco[p][s])
        {
            for(new g=0;g<=GROUPS;g++) if(lights[p][s][g] && lights[p][s][g]==objectid) return BeginNoel(p,litDeco[p][s]-1,action);
        }
    }
    if(type==SELECT_OBJECT_GLOBAL_OBJECT)
    {
        for(new i=0;i<LIMIT_NOEL;i++) if(obj[i])
        {
            if(obj[i]==objectid) return BeginNoel(p,i,action);
            for(new g=0;g<SOLIDS;g++) if(solid[i][g] && solid[i][g]==objectid) return BeginNoel(p,i,action);
        }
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
        return (listitem>=0 && listitem<sizeof MenuOrder) ? AddNoel(p,MenuOrder[listitem]) : 1;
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


