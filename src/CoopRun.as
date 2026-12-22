// CoopRun - co-op speedrun races for a VHOLUME lobby (host only).
// SPEC v2: AUTO runs (the mod owns the map list and moves the lobby with the game's own map command)
// or MANUAL tracking (the host picks the maps, the mod only listens and times).
// Per-player timer: locked splits + the running attempt; a full level restart banks the attempt
// (the total never goes down), a checkpoint reset changes nothing, pause freezes.
// Nothing here marks runs no-submit/TAS: every run submits exactly as it normally does.
// Keys: F10 menu, F9 board (both rebindable in Settings).

const FString CR_VERSION = "0.5.0";
const int CR_STRIDE = 64;          // split slots per player in the session save (max 64 maps)
const int CR_MAXMAPS = 32;         // leaderboard rows per player panel
const int CR_PLAYERS = 8;          // leaderboard panels (2 rows of 4)
const int CR_BIGMAX = 32;          // rows on the one-list board used with more than CR_PLAYERS players
const int CR_TCOLW = 9;            // SHARED board: width of one time column in characters
const int CR_MENU_ROWS = 7;        // selectable rows in the F10 menu (separators are not rows)
const float64 CR_WAITMAX = 60.0;   // seconds a map start waits for players who are not there yet
const int CR_PROBE_MAX = 3000;     // probe log lines kept
const float64 CR_POP = 2.1;        // seconds between chat lines (the game lets a player send one every 2 s)
const int CR_CHAT_LEN = 100;         // a longer message is split: the speech bubble has little room
const int CR_F_LATE = 1;           // flags in the session save
const int CR_F_DNF = 2;
const int CR_TEAMS_MAX = 4;
const int CR_TP_LIST = 12;         // players shown at once on the teams page
const int CR_SAVE_VERSION = 2;     // UCrSession shape version: a save from another shape is dropped on load

FLinearColor CrWhite() { return FLinearColor(0.92, 0.92, 0.92, 1); }
FLinearColor CrGrey() { return FLinearColor(0.55, 0.55, 0.58, 1); }
FLinearColor CrDim() { return FLinearColor(0.38, 0.38, 0.41, 1); }
FLinearColor CrGold() { return FLinearColor(1.0, 0.78, 0.2, 1); }
FLinearColor CrAccent() { return FLinearColor(0.45, 0.80, 0.85, 1); }
FLinearColor CrGreen() { return FLinearColor(0.35, 1.0, 0.45, 1); }
FLinearColor CrRed() { return FLinearColor(1.0, 0.35, 0.35, 1); }

// TEAMS: one colour per team (1..4).
FLinearColor CrTeamCol(int T)
{
    if (T == 1) return FLinearColor(0.40, 0.72, 1.0, 1);
    if (T == 2) return FLinearColor(1.0, 0.60, 0.25, 1);
    if (T == 3) return FLinearColor(0.50, 0.90, 0.50, 1);
    if (T == 4) return FLinearColor(0.85, 0.60, 1.0, 1);
    return CrGrey();
}

// ---- map lists ---------------------------------------------------------------------------------
// Main campaign order, racetrack first and credits last (the 32 campaign maps in the game's order;
// the same list Shuffle% uses).
TArray<FString> CrMainMaps()
{
    TArray<FString> M;
    M.Add("/Game/Levels/Gold/Gold_racetrack");
    M.Add("/Game/Levels/DemoConapt/Demo00_Conapt00");
    M.Add("/Game/Levels/Gold/Gold_ConaptProject04");
    M.Add("/Game/Levels/Gold/Gold_ConaptProject05");
    M.Add("/Game/Levels/Gold/Gold_fastlife02");
    M.Add("/Game/Levels/Gold/Gold_ConaptProject06");
    M.Add("/Game/Levels/Gold/Gold_ConaptProject08");
    M.Add("/Game/Levels/Gold/Gold_ConaptProject09");
    M.Add("/Game/Levels/DemoConapt/Demo02_Fastlife00");
    M.Add("/Game/Levels/DemoConapt/Demo03_Sewers00");
    M.Add("/Game/Levels/DemoConapt/Demo04_Sewers01");
    M.Add("/Game/Levels/Gold/Gold_roseau");
    M.Add("/Game/Levels/Gold/Gold_dreamland");
    M.Add("/Game/Levels/Gold/Gold_LaCiudadBaja");
    M.Add("/Game/Levels/Gold/Gold_Mechanisms01");
    M.Add("/Game/Levels/Gold/Gold_Mechanisms02");
    M.Add("/Game/Levels/Gold/Gold_fastlife00");
    M.Add("/Game/Levels/Gold/Gold_test02");
    M.Add("/Game/Levels/Gold/Gold_test04");
    M.Add("/Game/Levels/DemoConapt/Demo10_Dam");
    M.Add("/Game/Levels/Gold/Gold_OpenOffice_00");
    M.Add("/Game/Levels/DemoConapt/Demo07_Showers00");
    M.Add("/Game/Levels/Gold/Gold_Foire");
    M.Add("/Game/Levels/Gold/Gold_joan00");
    M.Add("/Game/Levels/Gold/Gold_test00");
    M.Add("/Game/Levels/Gold/Gold_test01");
    M.Add("/Game/Levels/Gold/Gold_windfans");
    M.Add("/Game/Levels/Gold/Gold_OpenOffice_01_alt");
    M.Add("/Game/Levels/Gold/Gold_Apogee_00");
    M.Add("/Game/Levels/Gold/Gold_Apogee_01");
    M.Add("/Game/Levels/Gold/Gold_Apogee_02");
    M.Add("/Game/Levels/Gold/Gold_Credits00");
    return M;
}

// The 31 B-side levels in the game's own order (read from its DA_MapList, build 27527208).
TArray<FString> CrBSideMaps()
{
    TArray<FString> M;
    M.Add("/Game/Levels/Gold/Gold_Atago");
    M.Add("/Game/Levels/DemoConapt/conapt00_inbounds");
    M.Add("/Game/Levels/ConaptProject/ConaptProject00");
    M.Add("/Game/Levels/Gold/Gold_Conapt05_lightsout");
    M.Add("/Game/Levels/Gold/Gold_EasyLife06");
    M.Add("/Game/Levels/Gold/Gold_Ozempic_01");
    M.Add("/Game/Levels/Gold/Gold_Ozempic_06");
    M.Add("/Game/Levels/Gold/Gold_Ozempic_08");
    M.Add("/Game/Levels/Gold/Gold_pirouette");
    M.Add("/Game/Levels/Gold/Gold_Portokalopita_02");
    M.Add("/Game/Levels/DemoConapt/Demo03_Sewers02");
    M.Add("/Game/Levels/Gold/Gold_daurade");
    M.Add("/Game/Levels/Gold/Gold_tsukuba");
    M.Add("/Game/Levels/Gold/Gold_bajareverse");
    M.Add("/Game/Levels/Gold/Gold_Mechanisms03");
    M.Add("/Game/Levels/Gold/Gold_knopf");
    M.Add("/Game/Levels/Gold/Gold_fastlife_B");
    M.Add("/Game/Levels/Gold/Gold_onlyup");
    M.Add("/Game/Levels/afterwork_00");
    M.Add("/Game/Levels/Gold/Gold_GironStraat");
    M.Add("/Game/Levels/Gold/Gold_dhust_02");
    M.Add("/Game/Levels/Gold/Gold_jetboil00");
    M.Add("/Game/Levels/Gold/Gold_nightlife");
    M.Add("/Game/Levels/Gold/Gold_garbek00");
    M.Add("/Game/Levels/Gold/Gold_test03");
    M.Add("/Game/Levels/Gold/Gold_test07");
    M.Add("/Game/Levels/Gold/Gold_windpipe");
    M.Add("/Game/Levels/Gold/Gold_StreetLife");
    M.Add("/Game/Levels/Gold/Gold_StreetLife01");
    M.Add("/Game/Levels/Gold/Gold_StreetLife02");
    M.Add("/Game/Levels/Gold/Gold_StreetLife03");
    return M;
}

// The name the game itself shows for a main or B-side level (DA_MapList); empty for anything else.
FString CrGameName(FString Map)
{
    FString A = CrAssetName(Map);
    if (A == "Gold_racetrack") return "racetrack00";
    if (A == "Demo00_Conapt00") return "conapt00";
    if (A == "Gold_ConaptProject04") return "conapt04";
    if (A == "Gold_ConaptProject05") return "conapt05";
    if (A == "Gold_fastlife02") return "admin";
    if (A == "Gold_ConaptProject06") return "conapt06";
    if (A == "Gold_ConaptProject08") return "conapt08";
    if (A == "Gold_ConaptProject09") return "conapt09";
    if (A == "Demo02_Fastlife00") return "conaptend";
    if (A == "Demo03_Sewers00") return "sewers00";
    if (A == "Demo04_Sewers01") return "sewers01";
    if (A == "Gold_roseau") return "roseau00";
    if (A == "Gold_dreamland") return "dreamland";
    if (A == "Gold_LaCiudadBaja") return "laciudadbaja";
    if (A == "Gold_Mechanisms01") return "mechanisms01";
    if (A == "Gold_Mechanisms02") return "mechanisms02";
    if (A == "Gold_fastlife00") return "vestiges";
    if (A == "Gold_test02") return "jungle01";
    if (A == "Gold_test04") return "jungle02";
    if (A == "Demo10_Dam") return "dam";
    if (A == "Gold_OpenOffice_00") return "openoffice00";
    if (A == "Demo07_Showers00") return "showers00";
    if (A == "Gold_Foire") return "foire";
    if (A == "Gold_joan00") return "joan00";
    if (A == "Gold_test00") return "mucuslife00";
    if (A == "Gold_test01") return "mucuslife01";
    if (A == "Gold_windfans") return "windfarm00";
    if (A == "Gold_OpenOffice_01_alt") return "openoffice01";
    if (A == "Gold_Apogee_00") return "apogee00";
    if (A == "Gold_Apogee_01") return "apogee01";
    if (A == "Gold_Apogee_02") return "apogee02";
    if (A == "Gold_Credits00") return "credits";
    if (A == "Gold_Atago") return "atago";
    if (A == "conapt00_inbounds") return "conapt00_inbounds";
    if (A == "ConaptProject00") return "og_conapt";
    if (A == "Gold_Conapt05_lightsout") return "conapt05_lightsout";
    if (A == "Gold_EasyLife06") return "easylife06";
    if (A == "Gold_Ozempic_01") return "ozempic01";
    if (A == "Gold_Ozempic_06") return "ozempic06";
    if (A == "Gold_Ozempic_08") return "ozempic08";
    if (A == "Gold_pirouette") return "pirouette";
    if (A == "Gold_Portokalopita_02") return "portokalopita02";
    if (A == "Demo03_Sewers02") return "sewers02";
    if (A == "Gold_daurade") return "daurade";
    if (A == "Gold_tsukuba") return "tsukuba";
    if (A == "Gold_bajareverse") return "bajareverse";
    if (A == "Gold_Mechanisms03") return "mechanisms03";
    if (A == "Gold_knopf") return "knopf";
    if (A == "Gold_fastlife_B") return "fragment";
    if (A == "Gold_onlyup") return "kreedz";
    if (A == "afterwork_00") return "afterwork00";
    if (A == "Gold_GironStraat") return "gironstraat";
    if (A == "Gold_dhust_02") return "dhust02";
    if (A == "Gold_jetboil00") return "jetboil00";
    if (A == "Gold_nightlife") return "nightlife";
    if (A == "Gold_garbek00") return "garbek00";
    if (A == "Gold_test03") return "mucuslife03";
    if (A == "Gold_test07") return "mucuslife07";
    if (A == "Gold_windpipe") return "windpipe";
    if (A == "Gold_StreetLife") return "streetlife00";
    if (A == "Gold_StreetLife01") return "streetlife01";
    if (A == "Gold_StreetLife02") return "streetlife02";
    if (A == "Gold_StreetLife03") return "streetlife03";
    return "";
}

// Short player-facing name of a level (the board has no room for full paths).
FString CrShort(FString Map)
{
    FString Known = CrGameName(Map);
    if (Known.Len() > 0)
        return Known;
    FString F = Map.Replace("/Game/Levels/Gold/", "").Replace("/Game/Levels/DemoConapt/", "").Replace("/Game/Levels/ConaptProject/", "");
    F = F.Replace("Gold_", "").Replace("Demo00_", "").Replace("Demo02_", "").Replace("Demo03_", "").Replace("Demo04_", "");
    F = F.Replace("Demo07_", "").Replace("Demo10_", "").Replace("ConaptProject", "conapt");
    F = F.Replace("/Game/Levels/", "");     // a map that sits in no folder of its own (afterwork_00)
    return F;
}

// The asset name the game's map command knows (/map was given these names): the last path piece.
FString CrAssetName(FString Map)
{
    TArray<FString> Parts;
    Map.ParseIntoArray(Parts, "/", true);
    if (Parts.Num() == 0)
        return Map;
    return Parts[Parts.Num() - 1];
}

// Does the level the game reports belong to this map path? The game's level name is a piece of the
// full package path, so Contains is the main test.
// The levels the game plays in laps (its bIsLapMode, checked on every main and B-side level).
bool CrIsLap(FString MapPath)
{
    return MapPath.Contains("racetrack") || MapPath.Contains("tsukuba");
}

bool CrMapIs(FString MapPath, FString Level)
{
    if (Level.Len() < 3)
        return false;
    if (MapPath == Level)
        return true;
    // the whole last part, never a piece of it: Gold_StreetLife is not Gold_StreetLife01
    TArray<FString> Parts;
    MapPath.ParseIntoArray(Parts, "/", true);
    if (Parts.Num() > 0)
    {
        FString Last = Parts[Parts.Num() - 1];
        if (Last == Level)
            return true;
    }
    return false;
}

FString CrPad(FString V, int N)
{
    FString R = V;
    while (R.Len() < N)
        R += " ";
    return R;
}

// Right-align in a column (numbers line up on the right).
FString CrPadL(FString V, int N)
{
    FString R = V;
    while (R.Len() < N)
        R = " " + R;
    return R;
}

// At most N characters (LeftChop is the string cut the game API binds).
FString CrCut(FString V, int N)
{
    if (N < 0)
        return "";
    if (V.Len() <= N)
        return V;
    return V.LeftChop(V.Len() - N);
}

// Cut to N characters in total, ending in "..." when something was cut.
FString CrEll(FString V, int N)
{
    if (N < 4 || V.Len() <= N)
        return CrCut(V, N);
    return V.LeftChop(V.Len() - (N - 3)) + "...";
}

int CrMs(float64 Seconds)
{
    if (Seconds <= 0)
        return 0;
    return Math::FloorToInt(Seconds * 1000.0 + 0.5);
}

// A float as plain text (f-strings cannot hold calls; the probe needs the exact number).
FString CrNum(float64 V)
{
    int Whole = Math::FloorToInt(V);
    int Frac = Math::FloorToInt((V - float64(Whole)) * 1000.0 + 0.5);
    if (Frac >= 1000)
    {
        Whole++;
        Frac = 0;
    }
    FString W = f"{Whole}";
    FString Fr = f"{Frac}";
    while (Fr.Len() < 3)
        Fr = "0" + Fr;
    return W + "." + Fr;
}

// An int as plain text (the log builds numbers with calls only).
FString CrI(int V)
{
    return f"{V}";
}

// Chat text plus its headline for the speech bubble next to the host's name (about 30 characters fit there).
// Kept together as "line<tab>headline", one per line.
FString CrSay(FString Text, FString Bubble)
{
    TArray<FString> Lines;
    Text.ParseIntoArray(Lines, "\n", true);
    FString Out = "";
    for (int i = 0; i < Lines.Num(); i++)
        Out += (i > 0 ? "\n" : "") + Lines[i] + "\t" + Bubble;
    return Out;
}

// "Head | part | part", cut into lines of at most CR_CHAT_LEN characters (one chat message per line).
FString CrWrap(FString Head, TArray<FString> Parts)
{
    FString Out = "";
    FString L = Head;
    for (int i = 0; i < Parts.Num(); i++)
    {
        if (L.Len() > 0 && L.Len() + 3 + Parts[i].Len() > CR_CHAT_LEN)
        {
            Out += L + "\n";
            L = Parts[i];
        }
        else
            L += (L.Len() > 0 ? " | " : "") + Parts[i];
    }
    return Out + L;
}

// A bool as 1/0 (a literal ternary inside a concatenation is not worth the risk).
FString CrB(bool V)
{
    return V ? "1" : "0";
}

// ---- time text ---------------------------------------------------------------------------------
// 1:02.345 (milli), 1:02.3 (tenth) and "-" for a missing time.
FString CrTime(int Ms)
{
    if (Ms <= 0)
        return "-";
    int M = Math::FloorToInt(float64(Ms) / 60000.0);
    int Rem = Ms - M * 60000;
    int Sec = Math::FloorToInt(float64(Rem) / 1000.0);
    int Milli = Rem - Sec * 1000;
    FString SS = Sec < 10 ? f"0{Sec}" : f"{Sec}";
    FString MM = Milli < 10 ? f"00{Milli}" : (Milli < 100 ? f"0{Milli}" : f"{Milli}");
    return f"{M}:{SS}.{MM}";
}

FString CrSplit(int Ms)
{
    if (Ms <= 0)
        return "-";
    int M = Math::FloorToInt(float64(Ms) / 60000.0);
    int Rem = Ms - M * 60000;
    int Sec = Math::FloorToInt(float64(Rem) / 1000.0);
    int Tenth = Math::FloorToInt(float64(Rem - Sec * 1000) / 100.0);
    FString SS = Sec < 10 ? f"0{Sec}" : f"{Sec}";
    return f"{M}:{SS}.{Tenth}";
}

// Same, but a zero time reads 0:00.0 (the player boxes show a total, "-" would look broken).
FString CrTenth(int Ms)
{
    if (Ms <= 0)
        return "0:00.0";
    return CrSplit(Ms);
}

// ---- saves -------------------------------------------------------------------------------------
// The run survives level loads in this slot. Per player arrays are kept
// side by side; splits are flat: row = player, index = row * CR_STRIDE + map.
UCLASS()
class UCrSession : USaveGame
{
    UPROPERTY()
    int Version = 0;               // CR_SAVE_VERSION when created; an older save is dropped on load
    UPROPERTY()
    bool bActive = false;
    UPROPERTY()
    bool bManual = false;
    UPROPERTY()
    bool bShuffled = false;
    UPROPERTY()
    int Timing = 0;                 // 0 = SPEEDRUN (reset/pause rules), 1 = LEVEL TIMES (the game's own number)
    UPROPERTY()
    int Mode = 0;                   // 0 = VS (every player races), 1 = SHARED (one team), 2 = TEAMS
    UPROPERTY()
    int Pool = 0;                   // 0 main, 1 B-sides
    UPROPERTY()
    TArray<FString> Order;           // map paths (auto: the whole list; manual: levels as played)
    UPROPERTY()
    TArray<int> MapDone;            // 1 = this map is closed
    UPROPERTY()
    TArray<FString> Ids;             // roster, one row per player
    UPROPERTY()
    TArray<FString> Names;
    UPROPERTY()
    TArray<int> Flags;              // CR_F_LATE / CR_F_DNF
    UPROPERTY()
    TArray<int> JoinMap;            // map index when the player first showed up (-1 = before map 0)
    UPROPERTY()
    TArray<int> Locked;             // sum of finished map splits
    UPROPERTY()
    TArray<int> Carry;              // time from maps left without a split (kept in the total)
    UPROPERTY()
    TArray<int> Banked;             // time on the current map before the current attempt
    UPROPERTY()
    TArray<int> Partials;           // time on maps left unfinished (flat like Splits; shown as DNF)
    UPROPERTY()
    TArray<int> Splits;             // flat, see above
    UPROPERTY()
    TArray<int> Team;               // TEAMS: the player's team, 1..4 (0 = in no team, does not count)
    UPROPERTY()
    TArray<int> TeamFrom;           // TEAMS: first map index that counts for the player's team
    UPROPERTY()
    int NumTeams = 2;
    UPROPERTY()
    int TeamSize = 0;               // TEAMS: players every team is counted with (a shorter team gets the lobby average)
    UPROPERTY()
    int Map = -1;                   // current map index (-1 = no run map loaded)
    UPROPERTY()
    FString CurMap;
    UPROPERTY()
    TArray<FString> Chat;            // chat lines still to send (the queue dies with the world, this does not)
    UPROPERTY()
    FString PendingLine;            // standings line to send when the next map starts
}

// TEAMS: what the host set and who picked what, before a run. Its own slot, because a run makes a new session.
UCLASS()
class UCrTeams : USaveGame
{
    UPROPERTY()
    int Num = 2;                    // teams, 2..4
    UPROPERTY()
    int Size = 0;                   // players per team: 0 = no limit, or 2..4
    UPROPERTY()
    TArray<FString> Ids;
    UPROPERTY()
    TArray<int> Team;
    UPROPERTY()
    FString Shown;                  // the line-up chat has already shown
    UPROPERTY()
    bool bNews = false;             // picks changed since then
    UPROPERTY()
    int MenuMode = -1;              // the menu's own choices, -1 = never set (then the last run's)
    UPROPERTY()
    int MenuTimer = 0;
    UPROPERTY()
    int MenuMaps = 0;
}

// Probe log (F4): raw per-player transitions, for testing checkpoint vs full restart.
UCLASS()
class UCrProbe : USaveGame
{
    UPROPERTY()
    TArray<FString> Lines;
}

// Always-on log: the last 300 lines, kept in the "CoopRunEvents" slot (same save mechanism as the probe).
UCLASS()
class UCrLog : USaveGame
{
    UPROPERTY()
    TArray<FString> Lines;
}

// The last finished run, as JSON, for the hub to read later.
UCLASS()
class UCrLast : USaveGame
{
    UPROPERTY()
    FString Json;
    UPROPERTY()
    TArray<FString> Lines;           // the final standings as sent to chat
}

// Live state of one player on the current level (rebuilt from PlayerSyncDatas every poll).
struct FCrRunner
{
    int64 Id = 0;
    int Row = -1;                   // index in the session's player arrays
    FString Name;
    bool bSeen = false;
    float64 LastSeen = 0;
    float64 PrevTime = 0;
    bool bPrevSet = false;
    bool bPrevFinished = true;
    bool bSawFinished = false;      // a finished state was seen on this attempt (lap maps)
    bool bStarted = false;          // moved at least once on this level attempt
    float64 Attempt = 0;            // live level clock of this attempt (moves down on a reset)
    bool bPaused = false;
    bool bSpectating = false;      // in the sync list as a spectator: never gets a split
    float64 LastProbe = 0;
    bool bGoWait = false;           // after the GO restart: ignore the stale clock until it reads ~0
}

// A simple panel: title, rows of text, footer, anchored top-left at a given spot.
UCLASS()
class UCrPanel : UUserWidget
{
    UCanvasPanel Root;
    UCanvasPanel Panel;
    UCanvasPanelSlot PanelSlot;
    UTextBlock Title;
    TArray<UTextBlock> Rows;
    UTextBlock Footer;
    FSlateFontInfo BaseFont;
    bool bGameFont = false;         // the menus: the game's own wide letters. The boards: the narrow default, the same on every map
    bool bBuilt = false;
    TArray<UTextBlock> Cells;       // SHARED board: one text block per table cell (real columns)
    int GridCols = 0;

    // A real table: faint cell lines plus one text block per cell, columns at fixed pixel positions.
    void BuildGrid(int NumRows, int NCols, float X0, float ColW, float RowStep, int RowSize, float W)
    {
        GridCols = NCols;
        float Top = 29.0;
        float Bottom = 29.0 + float(NumRows) * RowStep;
        FLinearColor Line = FLinearColor(1, 1, 1, 0.10);
        for (int r = 0; r <= NumRows; r++)
            AddRect(Line, 8, Top + float(r) * RowStep, W - 16, 1);
        for (int c = 0; c <= NCols; c++)
            AddRect(Line, X0 + float(c) * ColW - 4, Top, 1, Bottom - Top);
        AddRect(Line, 8, Top, 1, Bottom - Top);
        for (int r = 0; r < NumRows; r++)
            for (int c = 0; c < NCols; c++)
                Cells.Add(AddCell("", RowSize, CrWhite(), X0 + float(c) * ColW, 31.0 + float(r) * RowStep, ColW - 12.0, RowStep - 2.0));
    }

    void SetCell(int R, int C, FString V, FLinearColor Col)
    {
        int At = R * GridCols + C;
        if (At >= 0 && At < Cells.Num())
            SetLine(Cells[At], V, Col);
    }

    void Build(float X, float Y, float W, float H, int NumRows, int TitleSize, int RowSize, float RowStep)
    {
        if (bBuilt)
            return;
        Root = Cast<UCanvasPanel>(ConstructWidget(TSubclassOf<UWidget>(UCanvasPanel::StaticClass())));
        if (Root == nullptr)
            return;
        SetRootWidget(Root);
        BaseFont = FindGameFont();
        Panel = Cast<UCanvasPanel>(ConstructWidget(TSubclassOf<UWidget>(UCanvasPanel::StaticClass())));
        PanelSlot = Root.AddChildToCanvas(Panel);
        FAnchors Corner;
        Corner.Minimum = FVector2D(0, 0);
        Corner.Maximum = FVector2D(0, 0);
        PanelSlot.SetAnchors(Corner);
        PanelSlot.SetAlignment(FVector2D(0, 0));
        PanelSlot.SetPosition(FVector2D(X, Y));
        PanelSlot.SetSize(FVector2D(W, H));
        UImage Card = AddRect(FLinearColor(0.012, 0.014, 0.018, 0.82), 0, 0, W, H);
        Round(Card, 12.0, FLinearColor(1, 1, 1, 0.08));
        Title = AddText("", TitleSize, CrGold(), 12, 8);
        for (int r = 0; r < NumRows; r++)
            Rows.Add(AddText("", RowSize, CrWhite(), 12, 30 + r * RowStep));
        Footer = AddText("", 10, CrGrey(), 12, H - 18);
        bBuilt = true;
    }

    FSlateFontInfo FindGameFont()
    {
        UTextBlock Plain = Cast<UTextBlock>(ConstructWidget(TSubclassOf<UWidget>(UTextBlock::StaticClass())));
        if (!bGameFont)
            return Plain.Font;
        TArray<UUserWidget> Shown;
        Widget::GetAllWidgetsOfClass(Shown, UUserWidget::StaticClass(), true);
        for (int i = 0; i < Shown.Num(); i++)
        {
            if (Shown[i] == nullptr || Shown[i] == this)
                continue;
            TArray<UWidget> Inner;
            Shown[i].GetAllWidgets(Inner);
            for (int j = 0; j < Inner.Num(); j++)
            {
                UTextBlock Text = Cast<UTextBlock>(Inner[j]);
                if (Text != nullptr && Text.Font.FontObject != Plain.Font.FontObject && !Text.Font.bForceMonospaced)
                    return Text.Font;
            }
        }
        return Plain.Font;
    }

    // Rounded corners (the game's own rounded-box brush) with an optional thin outline.
    void Round(UImage Img, float Radius, FLinearColor Outline)
    {
        FSlateBrush Brush;
        Brush.DrawAs = ESlateBrushDrawType::RoundedBox;
        Brush.TintColor = FSlateColor(FLinearColor(1, 1, 1, 1));
        Brush.OutlineSettings.RoundingType = ESlateBrushRoundingType::FixedRadius;
        Brush.OutlineSettings.CornerRadii = FVector4(Radius, Radius, Radius, Radius);
        if (Outline.A > 0)
        {
            Brush.OutlineSettings.Width = float32(1.0);
            Brush.OutlineSettings.Color = FSlateColor(Outline);
        }
        FLinearColor C = Img.ColorAndOpacity;
        Img.SetBrush(Brush);
        Img.SetColorAndOpacity(C);
    }

    UImage AddRect(FLinearColor Color, float X, float Y, float SX, float SY)
    {
        UImage Img = Cast<UImage>(ConstructWidget(TSubclassOf<UWidget>(UImage::StaticClass())));
        Img.SetColorAndOpacity(Color);
        UCanvasPanelSlot S = Panel.AddChildToCanvas(Img);
        S.SetPosition(FVector2D(X, Y));
        S.SetSize(FVector2D(SX, SY));
        return Img;
    }

    UTextBlock AddText(FString Value, int Size, FLinearColor Color, float X, float Y)
    {
        UTextBlock Text = Cast<UTextBlock>(ConstructWidget(TSubclassOf<UWidget>(UTextBlock::StaticClass())));
        FSlateFontInfo Font = BaseFont;
        Font.Size = Size;
        Text.SetFont(Font);
        Text.SetColorAndOpacity(FSlateColor(Color));
        Text.SetShadowOffset(FVector2D(1, 1));
        Text.SetShadowColorAndOpacity(FLinearColor(0, 0, 0, 0.7));
        Text.SetText(FText::FromString(Value));
        UCanvasPanelSlot S = Panel.AddChildToCanvas(Text);
        S.SetPosition(FVector2D(X, Y));
        S.SetAutoSize(true);
        return Text;
    }

    // A table cell: fixed size, text right-aligned so numbers line up.
    UTextBlock AddCell(FString Value, int Size, FLinearColor Color, float X, float Y, float CW, float CH)
    {
        UTextBlock Text = Cast<UTextBlock>(ConstructWidget(TSubclassOf<UWidget>(UTextBlock::StaticClass())));
        FSlateFontInfo Font = BaseFont;
        Font.Size = Size;
        Text.SetFont(Font);
        Text.SetColorAndOpacity(FSlateColor(Color));
        Text.SetShadowOffset(FVector2D(1, 1));
        Text.SetShadowColorAndOpacity(FLinearColor(0, 0, 0, 0.7));
        Text.SetJustification(ETextJustify::Right);
        Text.SetText(FText::FromString(Value));
        UCanvasPanelSlot S = Panel.AddChildToCanvas(Text);
        S.SetPosition(FVector2D(X, Y));
        S.SetAutoSize(false);
        S.SetSize(FVector2D(CW, CH));
        return Text;
    }

    void SetLine(UTextBlock T, FString Value, FLinearColor C)
    {
        if (T == nullptr)
            return;
        T.SetText(FText::FromString(Value));
        T.SetColorAndOpacity(FSlateColor(C));
    }
}

// ---- the mod -----------------------------------------------------------------------------------
UCLASS()
class UCrSubsystem : UScriptWorldSubsystem
{
    UCrSession S;
    TArray<FCrRunner> Runners;      // live players on this level
    FString Level;
    bool bMenuOpen = false;
    bool bBoardOpen = false;
    bool bBoardAuto = false;       // the board was opened by the mod (map start), not by the key
    float64 BoardAutoAt = 0;       // when an auto-opened board hides again
    bool bProbe = false;
    float64 NextBoard = 0;
    float64 NextChat = 0;
    float64 NextProbeSave = 0;
    float64 MapEnteredAt = 0;
    FString LastMapWhy = "";
    float64 WatchAt = 0;            // character watch: real time of the level load
    int WatchStep = 0;
    bool bNoPawn = false;
    float64 GoCheckAt = 0;          // host: when to check that every player is running after GO
    int ChatSeen = -1;
    int MenuSel = 0;
    UTextBlock MHint;
    FVector2D MenuView;             // window size the menu was placed for
    bool bStopArmed = false;        // STOP RUN pressed once
    float64 StopArmedAt = 0;
    float64 RunEndedAt = -10;       // START RUN waits a moment after this, a press meant for STOP must not start one
    TArray<FString> ChatQ;
    TArray<FString> Sent;           // the last lines this mod said as the host
    FString MenuNote = "";          // a short message on the menu
    float64 MenuNoteAt = 0;
    TArray<FString> ProbeQ;
    bool bProbeDirty = false;

    // always-on log: last 300 lines to the Output Log and the "CoopRunEvents" save slot
    TArray<FString> LogQ;
    bool bLogDirty = false;
    float64 NextLogSave = 0;
    float64 NextMapLog = 0;

    // the game's own completion signal for the host player on a lap map:
    // baseline of LastLevelTimer / LastCompletionStatTime (written by EndTimer every lap)
    int FinBaseMap = -2;
    float64 FinBaseLt = -1;
    float64 FinBaseStat = -1;
    UCrPanel Menu;
    UCrSettingsPage SettingsPage;   // SETTINGS page (CrSettings.as)
    TArray<UCrPanel> BoardPanels;
    UCrPanel TeamBar;              // SHARED: the one vertical team board on the side
    int TeamBarPlayers = -1;        // player columns the SHARED board was built for (rebuild when it changes)
    int TeamBarMaps = -1;           // map rows it was built for
    int TeamBarVis = 0;             // map rows shown at once (the scroll window)
    int TeamBarColW = 9;            // characters per player column (min 9 = a time, max 12, grows with the longest name)
    int TeamBarLabW = 12;           // width of the map name column, in characters
    FVector2D BoardView;            // window size the board was placed for (rebuild when it changes)
    int BoardPanelSize = -1;        // board geometry built for this size setting (rebuild when it changes)
    int LobbyApplied = -1;          // lobby size set on this map (-1 = not yet)
    int BoardPanelMode = -1;        // ... and for this mode (the team line shifts the panels down)
    TArray<UTextBlock> MLabel;
    TArray<UTextBlock> MValue;
    UTextBlock MStatus;             // the small run status line at the top
    UImage MHover;

    // map switch wait (the Shuffle% leaderboard rule; only lives in this world)
    bool bSwitchWait = false;
    float64 SwitchAt = 0;
    bool bLbSeen = false;
    float64 LbSeenAt = 0;
    bool bLapWait = false;
    bool bLapRestarted = false;
    float64 LapRestartAt = 0;

    // hold + countdown at every AUTO start and map change (spec A)
    bool bHold = false;
    int HoldStage = 0;          // 0 = waiting for the level/roster, 1 = counting down
    float64 HoldAt = 0;
    float64 GoRestartAt = -1;   // when the GO restart happened (fallback for the bGoWait players)
    TArray<int64> Held;         // players frozen by us (unfreeze exactly these)

    // player-box totals during the countdown (spec F)
    bool bBoxOverride = false;
    float64 NextBox = 0;
    TArray<int64> BoxIds;           // what the boxes show during the countdown
    TArray<FString> BoxTexts;
    bool bStartNow = false;         // host pressed F8 while waiting for players
    bool bWaitTold = false;
    bool bKeyStart = false;

    // start-of-map message + countdown
    bool bPendingStart = false;
    float64 PendingAt = 0;

    // direct level load (fallback when the game's map command refuses a map): warn if nothing loads
    bool bOpenWait = false;
    float64 OpenWaitAt = 0;
    FString OpenWaitMap;
    bool bOpenChat = true;      // warn in chat (direct load) or log only (map command)

    // The settings page is a widget: it must be created with a player controller (a bare declaration stays null).
    bool EnsureSettingsPage()
    {
        if (SettingsPage != nullptr)
            return true;
        APlayerController PC0 = Gameplay::GetPlayerController(0);
        if (PC0 == nullptr)
            return false;
        SettingsPage = Cast<UCrSettingsPage>(WidgetBlueprint::CreateWidget(TSubclassOf<UUserWidget>(UCrSettingsPage::StaticClass()), PC0));
        if (SettingsPage == nullptr)
            return false;
        SettingsPage.CrLoad();
        return true;
    }

    // ---- setup ---------------------------------------------------------------------------------
    UFUNCTION(BlueprintOverride)
    void OnWorldBeginPlay()
    {
        MuRegister("CoopRun", "Co-op Speedrun", CR_VERSION, "Co-op speedrun races for a lobby: every map split, lowest total time wins.", this);
        if (MuIsOff("CoopRun"))
            return;
        Level = Gameplay::GetCurrentLevelName(true);
        S = LoadSession();
        if (S == nullptr)
            return;                     // never dereference a failed load below
        EnsureSettingsPage();           // key names etc. before Poll reads them (retried in Poll if no controller yet)
        TimingSel = S.Timing;
        MapsSel = RunMaps();
        ModeSel = S.Mode;
        TmLoad();
        if (!S.bActive && Tm != nullptr && Tm.MenuMode >= 0)
        {
            ModeSel = Tm.MenuMode;
            TimingSel = Tm.MenuTimer;
            MapsSel = Tm.MenuMaps;
        }
        // A save from an older mod version has a different shape: drop it instead of reading past the end.
        bool bShapeOk = S.Version == CR_SAVE_VERSION &&
            S.Names.Num() == S.Ids.Num() && S.Flags.Num() == S.Ids.Num() &&
            S.JoinMap.Num() == S.Ids.Num() && S.Locked.Num() == S.Ids.Num() &&
            S.Carry.Num() == S.Ids.Num() && S.Banked.Num() == S.Ids.Num() &&
            S.Team.Num() == S.Ids.Num() && S.TeamFrom.Num() == S.Ids.Num() &&
            S.MapDone.Num() == S.Order.Num();
        if (S.bActive && !bShapeOk)
        {
            S.bActive = false;
            S.Chat.Empty();
            S.PendingLine = "";
            SaveSession();
        }
        FString RunInfo = " no run";
        if (S != nullptr && S.bActive)
            RunInfo = " run active map " + CrI(S.Map + 1);
        CrLog("WORLD " + Level + " v" + CR_VERSION + RunInfo);
        SaveLog();

        ChatQ.Empty();
        ChatSeen = -1;
        for (int i = 0; i < S.Chat.Num(); i++)
            ChatQ.Add(S.Chat[i]);            // lines still waiting from the map before
        MapEnteredAt = Gameplay::GetRealTimeSeconds();
        Runners.Empty();
        bSwitchWait = false;
        bPendingStart = false;
        if (Level.Contains("MainMenu"))
        {
            // back at the menu: any run is over (a stale save must not come back on another map)
            if (Tm != nullptr && Tm.Ids.Num() > 0)
            {
                Tm.Ids.Empty();             // another lobby, other teams
                Tm.Team.Empty();
                Tm.Shown = "";
                TmSave();
            }
            if (S.bActive || S.Chat.Num() > 0)
            {
                S.bActive = false;
                S.Chat.Empty();
                S.PendingLine = "";
                SaveSession();
            }
            return;
        }
        WatchAt = Gameplay::GetRealTimeSeconds();
        if (S.bActive)
            EnterLevel();
        System::SetTimer(this, n"Poll", 0.02, true);
        System::SetTimer(this, n"MenuPoll", 0.02, true);
    }

    UCrSession LoadSession()
    {
        UCrSession C = Cast<UCrSession>(Gameplay::LoadGameFromSlot("CoopRunSession", 0));
        if (C == nullptr)
            C = Cast<UCrSession>(Gameplay::CreateSaveGameObject(TSubclassOf<USaveGame>(UCrSession::StaticClass())));
        return C;
    }

    void SaveSession()
    {
        if (S != nullptr)
            Gameplay::SaveGameToSlot(S, "CoopRunSession", 0);
    }

    // Key edge detection: the poll runs on a timer, so WasInputKeyJustPressed (true for one frame only) misses most presses.
    // Read the key state and compare with the last poll.
    bool bKeyF10 = false;
    bool bKeyF9 = false;
    bool bKeyF6 = false;
    bool bKeyF8 = false;
    bool bKeyUp = false;
    bool bKeyDown = false;
    FString MenuKeyName = "";      // the key the menu edge state belongs to (a rebind starts fresh)

    // R / Backspace (spec G2 correction): log which key was pressed and what Time did around it,
    // so the Director can learn which key is "restart level" and which is "load checkpoint".
    bool bKeyR = false;
    bool bKeyBack = false;
    FString KeyName = "";
    float64 KeyAt = -1;
    float64 KeyBefore = 0;

    // timing mode chosen in the menu (copied into the session when a run starts)
    int TimingSel = 0;
    // race mode chosen in the menu (VS / SHARED, copied into the session when a run starts)
    int ModeSel = 0;

    bool KeyEdge(APlayerController PC, FKey K, bool& Was)
    {
        bool bDown = PC.IsInputKeyDown(K);
        bool bEdge = bDown && !Was;
        Was = bDown;
        return bEdge;
    }

    // The runner of the player on this machine (the host in a lobby).
    int LocalRunnerIndex()
    {
        AVholumeLevelGameState Gs = GetGs();
        if (Gs == nullptr)
            return -1;
        for (int k = 0; k < Runners.Num(); k++)
        {
            if (Gs.IsLocalMulticastTarget(Runners[k].Id))
                return k;
        }
        return -1;
    }

    // A reset key went down: remember the time before it; KeyAfter writes what the time did after.
    void KeyDown(FString Name, float64 Now)
    {
        int K = LocalRunnerIndex();
        float64 Before = K >= 0 ? Runners[K].PrevTime : 0;
        int Att = K >= 0 ? CrMs(Runners[K].Attempt) : 0;
        int Bank = 0;
        if (K >= 0 && Runners[K].Row >= 0 && Runners[K].Row < S.Banked.Num())
            Bank = S.Banked[Runners[K].Row];
        KeyName = Name;
        KeyAt = Now;
        KeyBefore = Before;
        FString L = "KEY " + Name + " down time " + CrNum(Before) + " attempt " + CrI(Att) + " bank " + CrI(Bank) + " map " + CrI(S.Map + 1);
        CrLog(L);
        ProbeNote(L);
    }

    // Half a second after the key: the time after it, so a drop can be matched to the key.
    void KeyAfter(float64 Now)
    {
        if (KeyAt < 0 || Now < KeyAt + 0.5)
            return;
        int K = LocalRunnerIndex();
        float64 After = K >= 0 ? Runners[K].PrevTime : 0;
        int Att = K >= 0 ? CrMs(Runners[K].Attempt) : 0;
        int Bank = 0;
        if (K >= 0 && Runners[K].Row >= 0 && Runners[K].Row < S.Banked.Num())
            Bank = S.Banked[Runners[K].Row];
        FString L = "KEY " + KeyName + " after time " + CrNum(After) + " (before " + CrNum(KeyBefore) + ") attempt " + CrI(Att) + " bank " + CrI(Bank);
        CrLog(L);
        ProbeNote(L);
        KeyAt = -1;
    }

    AVholumeLevelGameState GetGs()
    {
        return Cast<AVholumeLevelGameState>(Gameplay::GetGameState());
    }

    bool IsHost(AVholumeLevelGameState Gs)
    {
        return Gs != nullptr && Gs.IsLocalMulticastTarget(Gs.GetHostPlayerId());
    }

    // ---- lobby size ----------------------------------------------------------------------------
    // The game keeps its limit (8) in one number on the host. A lobby made later reads it by itself; one that is
    // already open also gets its Steam limit and its lobby list entry updated. Nobody is ever sent away by this.
    void ApplyLobbySize(AVholumeLevelGameState Gs)
    {
        int Want = SettingsPage.CrLobbySize();
        if (Want == LobbyApplied)
            return;
        LobbyApplied = Want;
        UNewVholumeGameInstance GI = Cast<UNewVholumeGameInstance>(Gameplay::GetGameInstance());
        if (GI == nullptr)
            return;
        int In = Gs.PlayerSyncDatas.Num();
        int Cap = Want < In ? In : Want;
        if (GI.maxPlayerCount == Cap)
            return;                 // already so (8 on an untouched game: nothing is called)
        CrLog("LOBBY size " + CrI(GI.maxPlayerCount) + " -> " + CrI(Cap) + " (" + CrI(In) + " in)");
        GI.maxPlayerCount = Cap;
        if (!GI.IsHostingGame)
            return;                 // no lobby yet: the game reads the number when it makes one
        SIK_Matchmaking::SetLobbyMemberLimit(GI.CurrentVholumeLobbyId, Cap);
        GI.PublishLobbyPlayerCount(In);
    }

    // ---- character watch (log only) --------------------------------------------------------------
    // Players sometimes end up in a free camera after a map change. Every PC with the mod notes when it has no
    // character of its own a few seconds after the load, and when it gets one after all.
    void WatchCharacter(AVholumeLevelGameState Gs)
    {
        if (WatchStep >= 3 && !bNoPawn)
            return;
        float64 E = Gameplay::GetRealTimeSeconds() - WatchAt;
        bool bPawn = Cast<ANewParkourCharacter>(Gameplay::GetPlayerCharacter(0)) != nullptr;
        if (bNoPawn && bPawn)
        {
            bNoPawn = false;
            CrLog("CHARACTER back after " + CrNum(E));
            SaveLog();
        }
        if (WatchStep >= 3 || E < (WatchStep == 0 ? 4.0 : (WatchStep == 1 ? 8.0 : 15.0)))
            return;
        WatchStep++;
        if (bPawn)
            return;
        bNoPawn = true;
        CrLog("CHARACTER missing " + CrNum(E) + " s after the load, players in the list " + (Gs == nullptr ? "none (no game state)" : CrI(Gs.PlayerSyncDatas.Num())));
        SaveLog();
    }

    // Host, 5 s after GO: a clock still at zero means that player is not running (free camera, or just standing).
    void CheckRunning(AVholumeLevelGameState Gs, float64 Now)
    {
        if (GoCheckAt <= 0 || Now < GoCheckAt)
            return;
        GoCheckAt = 0;
        for (int i = 0; i < Gs.PlayerSyncDatas.Num(); i++)
        {
            FPlayerSyncedData D = Gs.PlayerSyncDatas[i];
            if (D.Time.GetTotalSeconds() > 0.05)
                continue;
            int Row = SaveRow(D.PlayerIdentity.PlayerId);
            CrLog("NOT RUNNING 5 s after GO: " + (Row >= 0 ? RowName(Row) : D.PlayerIdentity.PlayerName) + " spectating " + CrB(D.SpectatingPlayerId != 0) + " paused " + CrB(D.bIsPaused));
        }
    }

    // ---- the poll ------------------------------------------------------------------------------
    UFUNCTION()
    void Poll()
    {
        AVholumeLevelGameState Gs = GetGs();
        WatchCharacter(Gs);
        if (Gs == nullptr)
            return;
        if (!IsHost(Gs))
        {
            ReleaseHold(Gs, "not host");     // a host change mid-hold must never leave anyone frozen
            return;
        }
        if (!EnsureSettingsPage())
            return;
        ApplyLobbySize(Gs);
        float64 Now = Gameplay::GetRealTimeSeconds();
        APlayerController PC = Gameplay::GetPlayerController(0);
        if (PC != nullptr)
        {
            bool bCfgOpen = SettingsPage.CrIsOpen();
            bool bListen = SettingsPage.CrListening();
            bool bWasTeams = bTeamsOpen;
            // a rebind switches the key under the edge state: start that key fresh, so the press
            // that set it is not read as a second press (which would close the settings page)
            FString MenuName = SettingsPage.CrKeyMenuName();
            if (MenuName != MenuKeyName)
            {
                MenuKeyName = MenuName;
                bKeyF10 = PC.IsInputKeyDown(SettingsPage.CrKeyMenu());
            }
            // always read the edges, so a key pressed while the page was open never fires later
            bool bMenuE = KeyEdge(PC, SettingsPage.CrKeyMenu(), bKeyF10);
            bool bBoardE = KeyEdge(PC, SettingsPage.CrKeyBoard(), bKeyF9);
            if (bWasTeams)
            {
                if (bMenuE)                  // menu key = back from the teams page
                    TpClose();
            }
            else if (bCfgOpen)
            {
                if (bMenuE && !bListen)      // menu key = back from the settings page
                    SettingsPage.CrClose();
            }
            else
            {
                if (bMenuE) ToggleMenu();
                if (bBoardE) ToggleBoard();
            }
            // Spec G2 correction: the two reset keys (R / Backspace) with the time around them.
            if (S != nullptr && S.bActive)
            {
                bool bF8 = KeyEdge(PC, EKeys::F8, bKeyStart);
                if (bF8 && !bMenuOpen && !bCfgOpen && bHold && HoldStage == 0 && bWaitTold)
                    bStartNow = true;       // the host does not want to wait for the missing players
                if (KeyEdge(PC, EKeys::R, bKeyR))
                    KeyDown("R", Now);
                if (KeyEdge(PC, EKeys::BackSpace, bKeyBack))
                    KeyDown("Backspace", Now);
            }
        }
        FString Lv = Gameplay::GetCurrentLevelName(true);
        if (Lv != Level)
            HandleLevelChange();
        ChatTick(Gs);
        TmLineupTick(Gs, Now);
        if (S != nullptr && S.bActive)
        {
            PollLapFinish(Gs);
            TickHold(Gs, Now);
            CheckRunning(Gs, Now);
            SampleAll(Gs, Now);
            KeyAfter(Now);
            CheckMapClosed();
            if (bSwitchWait)
                TickSwitch(Now);
        }
        if (bPendingStart && Now >= PendingAt)
            FirePendingStart();
        FlushChat(Gs, Now);
        if (bOpenWait && Now >= OpenWaitAt)
        {
            bOpenWait = false;
            if (!CrMapIs(OpenWaitMap, Level))
            {
                if (bOpenChat)
                    TellHost("Could not load " + CrShort(OpenWaitMap) + ". Stop the run and start it again.", "Map did not load, see chat");
                else
                    CrLog("MAP CALL did not load " + CrShort(OpenWaitMap) + " (no level change in 10 s)");
            }
        }
        if (bProbeDirty && Now >= NextProbeSave)
        {
            NextProbeSave = Now + 1.0;
            SaveProbe();
        }
        if (bLogDirty && Now >= NextLogSave)
        {
            NextLogSave = Now + 1.0;
            SaveLog();
        }
        if (bBoardAuto && Now >= BoardAutoAt && !bHold)
        {
            // fallback (no GO came: countdown off or manual): the auto-opened board hides again.
            // With a hold running the board hides at GO (ReleaseHold), not before it.
            bBoardAuto = false;
            if (bBoardOpen)
            {
                bBoardOpen = false;
                HideBoard();
            }
        }
        if (bBoardOpen && Now >= NextBoard)
        {
            NextBoard = Now + 0.2;
            DrawBoard();
        }
    }

    void HandleLevelChange()
    {
        FString Old = Level;
        Level = Gameplay::GetCurrentLevelName(true);
        ReleaseHold(GetGs(), "level change");     // never keep anyone frozen across a level load
        FString MapInfo = " no session";
        if (S != nullptr)
            MapInfo = " map " + CrI(S.Map + 1);
        CrLog("LEVEL " + Old + " -> " + Level + MapInfo);
        bOpenWait = false;
        ProbeNote("level loaded");
        ChatSeen = -1;
        if (S == nullptr)
        {
            Runners.Empty();
            MapEnteredAt = Gameplay::GetRealTimeSeconds();
            return;
        }
        if (!S.bActive || Level.Contains("MainMenu"))
        {
            Runners.Empty();
            MapEnteredAt = Gameplay::GetRealTimeSeconds();
            return;
        }
        EnterLevel();
    }

    // Level (re)entered while a run is active: find our map and set it up.
    void EnterLevel()
    {
        bSwitchWait = false;        // any level load ends a pending switch wait
        float64 Now = Gameplay::GetRealTimeSeconds();
        int Found = FindMapInOrder(Level);
        CrLog("ENTER " + Level + " found " + CrI(Found) + " S.Map " + CrI(S.Map) + (S.bManual ? " manual" : " auto"));
        if (S.bManual)
        {
            EnterManualMap(Found, Now);
            return;
        }
        if (Found < 0)
        {
            LeaveMap(S.Map);
            S.Map = -1;
            S.CurMap = "";
            Runners.Empty();
            MapEnteredAt = Now;
            SaveSession();
            return;
        }
        bool bSame = Found == S.Map;
        if (bSame)
            BankCurrentAttempts();      // a reload of the same map keeps what was already run
        if (!bSame)
        {
            LeaveMap(S.Map);
            S.Map = Found;
            S.CurMap = S.Order[Found];
            for (int r = 0; r < S.Banked.Num(); r++)
                S.Banked[r] = 0;
            TmEnterMap();
        }
        Runners.Empty();
        MapEnteredAt = Now;
        if (!bSame)
        {
            BeginHold();                // spec A: hold + countdown at every map change
            AutoTeamBoard();            // SHARED: the one team board at the start of the map
        }
        SaveSession();
    }

    // The index of this level in the run: the current map first (a reload), then the list.
    int FindMapInOrder(FString Lv)
    {
        if (S == nullptr)
            return -1;
        if (S.Map >= 0 && S.Map < S.Order.Num() && CrMapIs(S.Order[S.Map], Lv))
            return S.Map;
        for (int i = 0; i < S.Order.Num(); i++)
        {
            if (CrMapIs(S.Order[i], Lv))
                return i;
        }
        return -1;
    }

    bool MapDoneAt(int M)
    {
        return S != nullptr && M >= 0 && M < S.MapDone.Num() && S.MapDone[M] != 0;
    }

    bool AnyMapDone()
    {
        if (S == nullptr)
            return false;
        for (int i = 0; i < S.MapDone.Num(); i++)
        {
            if (S.MapDone[i] != 0)
                return true;
        }
        return false;
    }

    // A level reload of the same map restarts the game's clock: keep the attempt in the total.
    void BankCurrentAttempts()
    {
        if (S == nullptr || S.Timing != 0)
            return;             // level times: the game's number at finish, nothing is banked
        for (int k = 0; k < Runners.Num(); k++)
        {
            int Row = Runners[k].Row;
            if (Row < 0 || S.Map < 0 || HasSplit(Row, S.Map))
                continue;
            EnsureRowArrays(Row);
            S.Banked[Row] = S.Banked[Row] + CrMs(Runners[k].Attempt);
        }
        SaveSession();
    }

    // The map is being left (next map, manual change): unfinished attempts stay in the total.
    void LeaveMap(int Old)    {
        if (S == nullptr || Old < 0 || Old >= S.Order.Num())
            return;
        for (int row = 0; row < S.Ids.Num(); row++)
        {
            if (HasSplit(row, Old))
                continue;
            int Add = S.Banked[row] + LiveAttemptOf(row);
            if (Add > 0)
            {
                if (S.Timing == 0)
                    S.Carry[row] = S.Carry[row] + Add;
                AddPartial(row, Old, Add);   // shown as DNF + time on that map (level times: not in the total)
            }
            S.Banked[row] = 0;
        }
        for (int k = 0; k < Runners.Num(); k++)
        {
            Runners[k].Attempt = 0;
            Runners[k].bStarted = false;
        }
        SaveSession();
    }

    // ---- manual mode ---------------------------------------------------------------------------
    void EnterManualMap(int Found, float64 Now)
    {
        if (Found >= 0 && Found == S.Map)
        {
            BankCurrentAttempts();
            Runners.Empty();
            MapEnteredAt = Now;
            return;             // the same level reloaded: stays locked, nothing new
        }
        int Old = S.Map;
        LeaveMap(Old);
        if (Old >= 0 && Old < S.Order.Num())
        {
            FString Line = SettingsPage.CrChatStandings() ? BuildMapLine(Old) : "";
            if (Line != "")
            {
                S.PendingLine = Line;
                bPendingStart = true;
                PendingAt = Now + 1.0;
            }
        }
        int Slot = Found;
        if (Slot < 0)
        {
            if (S.Order.Num() < CR_STRIDE)
            {
                S.Order.Add(Level);
                S.MapDone.Add(0);
                Slot = S.Order.Num() - 1;
            }
            else
                Slot = S.Order.Num() - 1;
        }
        S.Map = Slot;
        S.CurMap = S.Order[Slot];
        for (int r = 0; r < S.Banked.Num(); r++)
            S.Banked[r] = 0;
        TmEnterMap();
        Runners.Empty();
        MapEnteredAt = Now;
        AutoTeamBoard();            // SHARED: the one team board at the start of the map
        SaveSession();
    }

    // ---- players -------------------------------------------------------------------------------
    void SampleAll(AVholumeLevelGameState Gs, float64 Now)
    {
        int N = Gs.PlayerSyncDatas.Num();
        for (int i = 0; i < N; i++)
            SampleOne(Gs.PlayerSyncDatas[i], Now);
        // gone from the sync list for 5 s: DNF (unless they finished the map already)
        for (int k = 0; k < Runners.Num(); k++)
        {
            if (!Runners[k].bSeen || Now - Runners[k].LastSeen <= 5.0)
                continue;
            Runners[k].bSeen = false;
            if (bHold && HoldStage == 0)
                continue;                   // still waiting for everyone: the start waits for them to come back
            if (Runners[k].Row >= 0 && (S.Map < 0 || !HasSplit(Runners[k].Row, S.Map)))
                MarkDnf(Runners[k].Row, true);
        }
    }

    void SampleOne(FPlayerSyncedData D, float64 Now)
    {
        int64 Id = D.PlayerIdentity.PlayerId;
        int K = LiveRunner(Id);
        if (K < 0)
        {
            FCrRunner NR;
            NR.Id = Id;
            NR.Name = bBoxOverride ? "" : D.PlayerIdentity.PlayerName;
            NR.Row = EnsureRow(Id, NR.Name);
            NR.bSeen = true;
            NR.LastSeen = Now;
            NR.bPrevFinished = true;        // no finish edge for a level that was already finished
            Runners.Add(NR);
            K = Runners.Num() - 1;
        }
        FCrRunner R = Runners[K];
        // During the countdown the name slot holds our total (spec F): never read it back as a name.
        if (!bBoxOverride && D.PlayerIdentity.PlayerName.Len() > 0)
        {
            R.Name = D.PlayerIdentity.PlayerName;
            if (R.Row >= 0 && R.Row < S.Names.Num() && S.Names[R.Row] != R.Name)
                S.Names[R.Row] = R.Name;
        }
        R.bSeen = true;
        R.LastSeen = Now;
        R.bSpectating = D.SpectatingPlayerId != 0;
        if (R.Row >= 0 && R.Row < S.Flags.Num() && (S.Flags[R.Row] & CR_F_DNF) != 0)
            S.Flags[R.Row] = S.Flags[R.Row] - CR_F_DNF;     // back in the lobby
        float64 T = D.Time.GetTotalSeconds();
        if (R.bPrevSet && D.IsFinished != R.bPrevFinished)
        {
            CrLog("FIN FLAG " + R.Name + " " + CrB(R.bPrevFinished) + "->" + CrB(D.IsFinished) + " T " + CrNum(T) + " attempt " + CrNum(R.Attempt));
        }
        if (bProbe)
        {
            // raw numbers for checkpoint vs full restart testing (throttled: drops, edges, 2 s snapshots)
            bool bDrop = R.bPrevSet && T < R.PrevTime - 0.05;
            bool bEdge = R.bPrevSet && (D.IsFinished != R.bPrevFinished || D.bIsPaused != R.bPaused);
            bool bSnap = Now - R.LastProbe > 2.0 && (T > 0.0 || D.CurrentSpeed > 0.0);
            if (!R.bPrevSet || bDrop || bEdge || bSnap)
            {
                R.LastProbe = Now;
                FString Pz = D.bIsPaused ? " PAUSED" : "";
                FString Fin = D.IsFinished ? " FIN" : "";
                FString Tt = CrNum(T);
                FString Old = CrNum(R.PrevTime);
                FString Spd = CrNum(D.CurrentSpeed);
                FString Hs = CrNum(D.CurrentHorizontalSpeed);
                ProbeLine(R.Name + " time " + Tt + " (was " + Old + ")" + Fin + Pz + " speed " + Spd + " hspeed " + Hs);
            }
        }
        // Spec G1: nothing sampled during the hold counts. At GO every timer is restarted and the
        // attempt is zeroed, so moving early in the countdown leaks no seconds.
        if (bHold)
        {
            R.PrevTime = T;
            R.bPrevSet = true;
            R.bPrevFinished = D.IsFinished;
            R.bPaused = D.bIsPaused;
            Runners[K] = R;
            return;
        }
        // Spec G1: after the GO restart the clock must really read ~0 before counting again, so a
        // stale pre-GO value cannot leak into the attempt.
        if (R.bGoWait)
        {
            // fallback: if the clock never reads ~0 (a failed restart), count again after 3 s
            if (T > 0.5 && (GoRestartAt < 0 || Now < GoRestartAt + 3.0))
            {
                R.PrevTime = T;
                R.bPrevSet = true;
                R.bPrevFinished = D.IsFinished;
                R.bPaused = D.bIsPaused;
                Runners[K] = R;
                return;
            }
            R.bGoWait = false;
            R.bPrevSet = false;     // the GO restart is ours: no drop from the pre-GO clock
        }
        bool bLocked = R.Row >= 0 && S.Map >= 0 && HasSplit(R.Row, S.Map);
        if (!bLocked)
        {
            if (D.IsFinished && !R.bPrevFinished)
                R.bSawFinished = true;
            // SPEC RULE (confirmed 2026-12-20, same as Shuffle%): a drop of the player's level
            // clock means a reset to the level start. Bank the attempt that was just running (the
            // previous sample, LastLive) into the level's accumulated seconds and continue from the
            // new clock; on level 1 everything zeroes instead. No drop (rising or equal clock:
            // running, paused, checkpoint load, fall) changes nothing. No high-water mark.
            bool bDrop = R.bPrevSet && !D.IsFinished && T < R.PrevTime - 0.05;
            // Lap map: the lap loop restarts the clock after a finished lap. Once the split is
            // recorded that drop is ignored (bLocked above). If the finished state was seen this
            // attempt, the reset is that finished lap - handled here. Any other drop is a real
            // mid-lap reset and follows the normal rule below (SPEC DECISION 2026-12-20: a
            // Racetrack reset before the lap is finished is a reset like on any other level).
            // A finished lap, for players other than the host: the 10 Hz sync often misses the short
            // finished window, but the session-best time it carries is set to the lap time at the finish.
            bool bLapDone = R.bSawFinished || (D.bHasSessionBestTime && R.PrevTime > 3.0
                && R.PrevTime > D.SessionBestTime.GetTotalSeconds() - 0.15     // shorter than the best = not a finished lap
                && R.PrevTime < D.SessionBestTime.GetTotalSeconds() + 2.0);
            if (bDrop && IsLapMap() && T <= 1.0 && bLapDone)
            {
                // The finished lap: never wipe the run and never bank here (the finished lap's
                // time comes from the game's own completion signal, PollLapFinish; banking it
                // too would count the lap twice). Record the split here as well, because the
                // 10 Hz player sync can miss the short finished window for the other players.
                if (R.Attempt > 3.0 && R.Row >= 0)
                {
                    int Bank = R.Row < S.Banked.Num() ? S.Banked[R.Row] : 0;
                    // The last sample is up to 0.1 s before the line (#157). The session best is the exact lap when
                    // this lap set it: only then it sits just above the last sample.
                    float64 Lap = R.Attempt;
                    float64 Best = D.bHasSessionBestTime ? D.SessionBestTime.GetTotalSeconds() : 0.0;
                    if (Best >= Lap - 0.02 && Best <= Lap + 0.5)
                        Lap = Best;
                    CrLog("LAP DROP SPLIT " + R.Name + " row " + CrI(R.Row) + " attempt " + CrNum(R.Attempt) + " best " + CrNum(Best) + " use " + CrNum(Lap) + " bank " + CrI(Bank));
                    RecordSplit(R.Row, S.Map, Bank + CrMs(Lap));
                }
                CrLog("LAP CLOCK RESET " + R.Name + " prev " + CrNum(R.PrevTime) + " now " + CrNum(T) + " attempt " + CrNum(R.Attempt));
                R.Attempt = 0;
                R.bStarted = false;
                R.bSawFinished = false;
                SaveSession();
            }
            else if (S.Timing == 1 && bDrop)
            {
                // Level times: the split is the game's own number at finish; a reset only makes
                // that number smaller. Nothing is banked, zeroed or frozen.
                CrLog("LEVEL TIMES RESET " + R.Name + " prev " + CrNum(R.PrevTime) + " now " + CrNum(T));
                R.Attempt = T;
            }
            else if (S.Timing == 0 && bDrop)
            {
                if (S.Map == 0 && R.Row >= 0 && !HasSplit(R.Row, 0))
                {
                    // Level 1: a reset before it is finished resets everything to 0.
                    EnsureRowArrays(R.Row);
                    S.Locked[R.Row] = 0;
                    S.Carry[R.Row] = 0;
                    S.Banked[R.Row] = 0;
                    ClearPartials(R.Row);
                    CrLog("LEVEL 1 RESET " + R.Name + " prev " + CrNum(R.PrevTime) + " now " + CrNum(T));
                    ProbeNote("LEVEL 1 RESET " + R.Name);
                }
                else if (R.Row >= 0)
                {
                    // Reset to the level start (not level 1): the attempt is banked, the split
                    // keeps everything run so far and the total freezes at its value until the
                    // player moves again. The line keeps the analyzer's "FULL RESTART" shape:
                    // with the Shuffle% rule every clock drop is a reset.
                    EnsureRowArrays(R.Row);
                    S.Banked[R.Row] = S.Banked[R.Row] + CrMs(R.PrevTime);
                    CrLog("FULL RESTART " + R.Name + " prev " + CrNum(R.PrevTime) + " now " + CrNum(T) + " bank " + CrNum(R.PrevTime));
                    ProbeNote("FULL RESTART " + R.Name + " bank " + CrNum(R.PrevTime));
                }
                R.Attempt = T;         // continue from the new clock
                R.bStarted = false;
                R.bSawFinished = false;
                SaveSession();
            }
            if (!D.bIsPaused && !D.IsFinished && (D.CurrentSpeed > 1.0 || D.CurrentHorizontalSpeed > 1.0))
                R.bStarted = true;
            if (!D.bIsPaused && !D.IsFinished && R.bStarted)
                R.Attempt = T;      // the live clock in both modes: a reset moves it down, never up
        }
        if (D.IsFinished && !R.bPrevFinished && R.Row >= 0 && S.Map >= 0 && !bLocked)
        {
            if (S.Timing == 1)
            {
                // Spec: LEVEL TIMES - the split is exactly the game's level time at finish.
                int Ms = CrMs(T);
                if (Ms <= 0)
                    Ms = CrMs(R.Attempt);
                CrLog("SPLIT LEVEL TIME " + R.Name + " row " + CrI(R.Row) + " map " + CrI(S.Map + 1) + " T " + CrNum(T) + " use " + CrI(Ms));
                RecordSplit(R.Row, S.Map, Ms);
            }
            else
            {
                float64 Fin = T > R.Attempt ? T : R.Attempt;
                int Ms = CrMs(Fin);
                int Bank = R.Row < S.Banked.Num() ? S.Banked[R.Row] : 0;
                CrLog("SPLIT EDGE " + R.Name + " row " + CrI(R.Row) + " map " + CrI(S.Map + 1) + " T " + CrNum(T) + " attempt " + CrNum(R.Attempt) + " bank " + CrI(Bank) + " use " + CrI(Bank + Ms));
                RecordSplit(R.Row, S.Map, Bank + Ms);
            }
            R.Attempt = 0;
        }
        R.PrevTime = T;
        R.bPrevSet = true;
        R.bPrevFinished = D.IsFinished;
        R.bPaused = D.bIsPaused;
        Runners[K] = R;
    }

    int LiveRunner(int64 Id)
    {
        for (int i = 0; i < Runners.Num(); i++)
        {
            if (Runners[i].Id == Id)
                return i;
        }
        return -1;
    }

    int LiveOf(int Row)
    {
        for (int i = 0; i < Runners.Num(); i++)
        {
            if (Runners[i].Row == Row)
                return i;
        }
        return -1;
    }

    int SaveRow(int64 Id)
    {
        if (S == nullptr)
            return -1;
        FString Key = f"{Id}";
        for (int i = 0; i < S.Ids.Num(); i++)
        {
            if (S.Ids[i] == Key)
                return i;
        }
        return -1;
    }

    void EnsureRowArrays(int Row)
    {
        while (S.Ids.Num() <= Row)
            S.Ids.Add("");
        while (S.Names.Num() <= Row)
            S.Names.Add("");
        while (S.Flags.Num() <= Row)
            S.Flags.Add(0);
        while (S.JoinMap.Num() <= Row)
            S.JoinMap.Add(-1);
        while (S.Locked.Num() <= Row)
            S.Locked.Add(0);
        while (S.Carry.Num() <= Row)
            S.Carry.Add(0);
        while (S.Banked.Num() <= Row)
            S.Banked.Add(0);
        while (S.Team.Num() <= Row)
            S.Team.Add(0);
        while (S.TeamFrom.Num() <= Row)
            S.TeamFrom.Add(0);
    }

    int EnsureRow(int64 Id, FString Nm)
    {
        if (S == nullptr)
            return -1;
        int R = SaveRow(Id);
        if (R >= 0)
            return R;
        R = S.Ids.Num();
        EnsureRowArrays(R);
        S.Ids[R] = f"{Id}";
        S.Names[R] = Nm;
        S.JoinMap[R] = S.Map;
        bool bLate = S.Map > 0 || AnyMapDone();
        if (bLate)
            S.Flags[R] = CR_F_LATE;
        CrLog("ROSTER + " + Nm + " id " + f"{Id}" + " row " + CrI(R) + " map " + CrI(S.Map) + (bLate ? " late" : ""));
        SaveSession();
        return R;
    }

    bool LateForMap(int Row)
    {
        if (S == nullptr || Row < 0 || Row >= S.JoinMap.Num())
            return false;
        return S.JoinMap[Row] > S.Map;
    }

    // ---- splits and totals ---------------------------------------------------------------------
    bool HasSplit(int Row, int M)
    {
        if (S == nullptr || Row < 0 || M < 0)
            return false;
        int At = Row * CR_STRIDE + M;
        return At < S.Splits.Num() && S.Splits[At] > 0;
    }

    int SplitOf(int Row, int M)
    {
        if (S == nullptr || Row < 0 || M < 0)
            return 0;
        int At = Row * CR_STRIDE + M;
        if (At >= S.Splits.Num())
            return 0;
        return S.Splits[At];
    }

    // Time spent on a map that was left without being finished (shown as DNF, kept in the total).
    int PartialOf(int Row, int M)
    {
        if (S == nullptr || Row < 0 || M < 0)
            return 0;
        int At = Row * CR_STRIDE + M;
        if (At >= S.Partials.Num())
            return 0;
        return S.Partials[At];
    }

    void AddPartial(int Row, int M, int Ms)
    {
        if (S == nullptr || Row < 0 || M < 0 || Ms <= 0)
            return;
        int At = Row * CR_STRIDE + M;
        while (S.Partials.Num() <= At)
            S.Partials.Add(0);
        S.Partials[At] = S.Partials[At] + Ms;
    }

    void ClearPartials(int Row)
    {
        if (S == nullptr || Row < 0)
            return;
        for (int m = 0; m < CR_STRIDE; m++)
        {
            int At = Row * CR_STRIDE + m;
            if (At < S.Partials.Num())
                S.Partials[At] = 0;
        }
    }

    // The level in progress for a player (0 when frozen or already split).
    int LiveAttemptOf(int Row)
    {
        if (S == nullptr || !S.bActive || S.Map < 0 || HasSplit(Row, S.Map))
            return 0;
        int K = LiveOf(Row);
        if (K < 0 || !Runners[K].bStarted)
            return 0;
        return CrMs(Runners[K].Attempt);
    }

    // All time on the current map so far: banked resets + the running attempt.
    int LiveAccumOf(int Row)
    {
        if (S == nullptr || !S.bActive || S.Map < 0 || HasSplit(Row, S.Map))
            return 0;
        int B = Row < S.Banked.Num() ? S.Banked[Row] : 0;
        return B + LiveAttemptOf(Row);
    }

    int TotalOf(int Row)
    {
        if (S == nullptr || Row < 0 || Row >= S.Ids.Num())
            return 0;
        int L = Row < S.Locked.Num() ? S.Locked[Row] : 0;
        if (S.Timing == 1)
            return L;           // level times: the total is the sum of the finished splits
        int C = Row < S.Carry.Num() ? S.Carry[Row] : 0;
        int B = Row < S.Banked.Num() ? S.Banked[Row] : 0;
        return L + C + B + LiveAttemptOf(Row);
    }

    // ---- shared (team) mode ---------------------------------------------------------------------
    // One team, no competition (spec MODE VS / SHARED). A map's team time follows the setting SHARED TIME:
    // LONGEST = the slowest player's time on it (a player who left it unfinished only counts when nobody
    // finished), ADDED UP = everybody's time on it together. Player times follow the TIMER either way.
    int TeamMapTime(int M)
    {
        if (S == nullptr || M < 0 || M >= S.Order.Num())
            return 0;
        int Sum = 0;
        int Long = 0;
        int LongPart = 0;
        for (int p = 0; p < S.Ids.Num(); p++)
        {
            int Sp = SplitOf(p, M);
            int Pt = Sp > 0 ? 0 : PartialOf(p, M);
            Sum += Sp + Pt;
            if (Sp > Long)
                Long = Sp;
            if (Pt > LongPart)
                LongPart = Pt;
        }
        if (SettingsPage.CrSharedSum())
            return Sum;
        return Long > 0 ? Long : LongPart;
    }

    // The same for the map being played, with every player's time so far.
    int TeamLiveMap()
    {
        if (S == nullptr || S.Map < 0 || S.Map >= S.Order.Num())
            return 0;
        int Sum = 0;
        int Long = 0;
        for (int p = 0; p < S.Ids.Num(); p++)
        {
            int V = SplitOf(p, S.Map);
            if (V <= 0)
                V = PartialOf(p, S.Map) + LiveAccumOf(p);
            Sum += V;
            if (V > Long && !IsDnf(p))
                Long = V;
        }
        return SettingsPage.CrSharedSum() ? Sum : Long;
    }

    // Sum of the finished maps' team times (the number chat and the countdown boxes show).
    int TeamTotal()
    {
        if (S == nullptr)
            return 0;
        int T = 0;
        for (int m = 0; m < S.Order.Num(); m++)
        {
            if (MapDoneAt(m))
                T += TeamMapTime(m);
        }
        return T;
    }

    // For the board while a map is still running: the total so far includes the live map.
    int TeamTotalLive()
    {
        int T = TeamTotal();
        if (S != nullptr && S.bActive && S.Map >= 0 && S.Map < S.Order.Num() && !MapDoneAt(S.Map))
            T += TeamLiveMap();
        return T;
    }

    // The number the SHARED board and the final line show: live during the run, and at run end the
    // finished maps plus the map the run stopped on (FinishRun banked it into the partials).
    int TeamTotalShown()
    {
        if (S == nullptr)
            return 0;
        if (S.bActive)
            return TeamTotalLive();
        int T = TeamTotal();
        if (S.Map >= 0 && S.Map < S.Order.Num() && !MapDoneAt(S.Map))
            T += TeamMapTime(S.Map);
        return T;
    }

    // ---- TEAMS ----------------------------------------------------------------------------------
    // Rules (CoopRun\TEAMS-PLAN.md). TEAM TIME = ADDED UP: every team is counted with TeamSize players on every map; a
    // missing one (left, never there, joined later) gets the average time of everyone who finished the map. LONGEST:
    // the slowest of the team's own players, nothing is filled in. A time with an average in it is marked with *.
    UCrTeams Tm;
    int TmRev = 0;                  // goes up whenever a team time can change
    int TmRevSeen = -1;
    int TmMapSeen = -9;
    bool bTmSumSeen = false;
    int TmForce = -1;               // count this map although it is still the current one (manual: leaving it)
    TArray<int> TmVal;              // team * CR_STRIDE + map
    TArray<int> TmEst;
    TArray<int> TmTot;
    TArray<int> TmTotEst;
    int TmMapsIn = 0;               // maps in the totals
    float64 LineupAt = 0;
    FString LineupKey = "";

    void TmLoad()
    {
        Tm = Cast<UCrTeams>(Gameplay::LoadGameFromSlot("CoopRunTeams", 0));
        if (Tm == nullptr)
            Tm = Cast<UCrTeams>(Gameplay::CreateSaveGameObject(TSubclassOf<USaveGame>(UCrTeams::StaticClass())));
        if (Tm == nullptr)
            return;
        if (Tm.Num < 2 || Tm.Num > CR_TEAMS_MAX)
            Tm.Num = 2;
        if (Tm.Size != 0 && (Tm.Size < 2 || Tm.Size > 4))
            Tm.Size = 0;
        while (Tm.Team.Num() < Tm.Ids.Num())
            Tm.Team.Add(0);
    }

    void TmSave()
    {
        if (Tm != nullptr)
            Gameplay::SaveGameToSlot(Tm, "CoopRunTeams", 0);
    }

    // ---- before the run: who picked what
    int TmPickOf(int64 Id)
    {
        if (Tm == nullptr)
            return 0;
        FString Key = f"{Id}";
        for (int i = 0; i < Tm.Ids.Num(); i++)
        {
            if (Tm.Ids[i] == Key)
                return Tm.Team[i] <= Tm.Num ? Tm.Team[i] : 0;
        }
        return 0;
    }

    void TmSetPick(int64 Id, int T)
    {
        if (Tm == nullptr)
            return;
        FString Key = f"{Id}";
        int At = -1;
        for (int i = 0; i < Tm.Ids.Num(); i++)
        {
            if (Tm.Ids[i] == Key)
                At = i;
        }
        if (At < 0)
        {
            Tm.Ids.Add(Key);
            Tm.Team.Add(0);
            At = Tm.Ids.Num() - 1;
        }
        if (Tm.Team[At] != T)
            Tm.bNews = true;
        Tm.Team[At] = T;
        TmSave();
        CrLog("TEAMS pick " + Key + " team " + CrI(T));
    }

    // Players here who picked team T, without Except.
    int TmPicked(AVholumeLevelGameState Gs, int T, int64 Except)
    {
        int N = 0;
        for (int i = 0; Gs != nullptr && i < Gs.PlayerSyncDatas.Num(); i++)
        {
            int64 Id = Gs.PlayerSyncDatas[i].PlayerIdentity.PlayerId;
            if (Id != Except && TmPickOf(Id) == T)
                N++;
        }
        return N;
    }

    // The teams as a run would start with them, in the order of the lobby list: the picks, then everyone without
    // one to the smallest team. 0 = every team is full.
    TArray<int> TmPlan(AVholumeLevelGameState Gs)
    {
        TArray<int> Out;
        TArray<int> Count;
        for (int t = 0; t <= CR_TEAMS_MAX; t++)
            Count.Add(0);
        if (Gs == nullptr || Tm == nullptr)
            return Out;
        for (int i = 0; i < Gs.PlayerSyncDatas.Num(); i++)
        {
            int T = TmPickOf(Gs.PlayerSyncDatas[i].PlayerIdentity.PlayerId);
            if (T > 0 && Tm.Size > 0 && Count[T] >= Tm.Size)
                T = 0;
            Out.Add(T);
            Count[T] = Count[T] + 1;
        }
        for (int i = 0; i < Out.Num(); i++)
        {
            if (Out[i] != 0)
                continue;
            int Best = 0;
            for (int t = 1; t <= Tm.Num; t++)
            {
                if (Tm.Size > 0 && Count[t] >= Tm.Size)
                    continue;
                if (Best == 0 || Count[t] < Count[Best])
                    Best = t;
            }
            Out[i] = Best;
            if (Best > 0)
                Count[Best] = Count[Best] + 1;
        }
        return Out;
    }

    int TmCountIn(TArray<int> Plan, int T)
    {
        int N = 0;
        for (int i = 0; i < Plan.Num(); i++)
        {
            if (Plan[i] == T)
                N++;
        }
        return N;
    }

    bool TmReady()
    {
        TArray<int> Plan = TmPlan(GetGs());
        int Used = 0;
        for (int t = 1; t <= CR_TEAMS_MAX; t++)
        {
            if (TmCountIn(Plan, t) > 0)
                Used++;
        }
        if (Used >= 2)
            return true;
        CrLog("TEAMS start refused, teams with players " + CrI(Used));
        TellHost("Put players in at least two teams first.", "Pick at least two teams first");
        return false;
    }

    // "team 2", "team two" or "team2", and nothing else in the message. 0 = not a pick.
    int TmWord(TArray<FString> P)
    {
        FString W = "";
        if (P.Num() == 2 && P[0] == "team")
            W = P[1];
        else if (P.Num() == 1)
            W = P[0];
        else
            return 0;
        bool bOne = P.Num() == 1;
        if (bOne ? W == "team1" : (W == "1" || W == "one"))
            return 1;
        if (bOne ? W == "team2" : (W == "2" || W == "two"))
            return 2;
        if (bOne ? W == "team3" : (W == "3" || W == "three"))
            return 3;
        if (bOne ? W == "team4" : (W == "4" || W == "four"))
            return 4;
        return 0;
    }

    void TmChatPick(AVholumeLevelGameState Gs, int64 Id, int T)
    {
        if (Tm == nullptr || (S != nullptr && S.bActive))
            return;                 // locked during a run
        if (T > Tm.Num)
        {
            QueueChat(CrSay("There are only " + CrI(Tm.Num) + " teams, pick 1 to " + CrI(Tm.Num), "There are only " + CrI(Tm.Num) + " teams"));
            return;
        }
        if (Tm.Size > 0 && TmPicked(Gs, T, Id) >= Tm.Size)
        {
            QueueChat(CrSay("Team " + CrI(T) + " is full, pick another one", "Team " + CrI(T) + " is full"));
            return;
        }
        TmSetPick(Id, T);
    }

    void TmShuffle(AVholumeLevelGameState Gs)
    {
        if (Gs == nullptr || Tm == nullptr)
            return;
        TArray<int> Ord;
        for (int i = 0; i < Gs.PlayerSyncDatas.Num(); i++)
            Ord.Add(i);
        for (int i = Ord.Num() - 1; i > 0; i--)
        {
            int j = Math::RandRange(0, i);
            int V = Ord[i];
            Ord[i] = Ord[j];
            Ord[j] = V;
        }
        int T = 0;
        for (int i = 0; i < Ord.Num(); i++)
        {
            T = T >= Tm.Num ? 1 : T + 1;
            bool bSpot = Tm.Size == 0 || i < Tm.Num * Tm.Size;
            TmSetPick(Gs.PlayerSyncDatas[Ord[i]].PlayerIdentity.PlayerId, bSpot ? T : 0);
        }
    }

    // Chat shows the line-up once, a few seconds after the last change, when everybody here has picked.
    void TmLineupTick(AVholumeLevelGameState Gs, float64 Now)
    {
        if (ModeSel != 2 || Tm == nullptr || !Tm.bNews || (S != nullptr && S.bActive) || Now < LineupAt)
            return;
        LineupAt = Now + 1.0;
        int N = Gs.PlayerSyncDatas.Num();
        if (N < 2)
            return;
        TArray<FString> Parts;
        int Used = 0;
        for (int t = 1; t <= Tm.Num; t++)
        {
            TArray<FString> Ids;
            TArray<FString> Names;
            for (int i = 0; i < N; i++)
            {
                if (TmPickOf(Gs.PlayerSyncDatas[i].PlayerIdentity.PlayerId) != t)
                    continue;
                int64 Id = Gs.PlayerSyncDatas[i].PlayerIdentity.PlayerId;
                Ids.Add(f"{Id}");
                // the player boxes can show times in place of the name: a name seen before wins
                int Row = SaveRow(Id);
                Names.Add(bBoxOverride && Row >= 0 ? RowName(Row) : Gs.PlayerSyncDatas[i].PlayerIdentity.PlayerName);
            }
            FString Who = TmList(Ids, Names);
            if (Who.Len() == 0)
                continue;
            Used++;
            Parts.Add("Team " + CrI(t) + ": " + Who);
        }
        FString Line = CrWrap("", Parts);
        if (Used < 2 || TmPicked(Gs, 0, 0) > 0 || Line == Tm.Shown)
        {
            LineupKey = "";
            return;
        }
        if (Line != LineupKey)
        {
            LineupKey = Line;
            LineupAt = Now + 4.0;   // the host may still be moving people
            return;
        }
        Tm.Shown = Line;
        Tm.bNews = false;
        TmSave();
        QueueChat(CrSay(Line, "Teams are set, see chat"));
    }

    // ---- during the run
    void TmBegin(AVholumeLevelGameState Gs)
    {
        TArray<int> Plan = TmPlan(Gs);
        S.NumTeams = Tm.Num;
        S.TeamSize = 0;
        for (int i = 0; i < Plan.Num() && i < Gs.PlayerSyncDatas.Num(); i++)
        {
            int Row = SaveRow(Gs.PlayerSyncDatas[i].PlayerIdentity.PlayerId);
            if (Row < 0)
                continue;
            S.Team[Row] = Plan[i];
            S.TeamFrom[Row] = 0;
        }
        for (int t = 1; t <= S.NumTeams; t++)
        {
            int N = TmCountIn(Plan, t);
            if (N > S.TeamSize)
                S.TeamSize = N;
        }
        TmRev++;
        CrLog("TEAMS begin size " + CrI(S.TeamSize) + " " + TmLineupRun());
    }

    int TmOf(int Row)
    {
        if (S == nullptr || S.Mode != 2 || Row < 0 || Row >= S.Team.Num())
            return 0;
        return S.Team[Row];
    }

    // Does this player count on map M? Always, outside TEAMS.
    bool TmCountsAt(int Row, int M)
    {
        if (S == nullptr || S.Mode != 2)
            return true;
        return TmOf(Row) > 0 && S.TeamFrom[Row] <= M;
    }

    // The teams that have players, 1..4.
    TArray<int> TmCols()
    {
        TArray<int> Out;
        for (int t = 1; S != nullptr && t <= S.NumTeams; t++)
        {
            for (int p = 0; p < S.Ids.Num(); p++)
            {
                if (TmOf(p) == t)
                {
                    Out.Add(t);
                    break;
                }
            }
        }
        return Out;
    }

    // Players of the team who are here (not DNF) and count on the current map.
    int TmHere(int T)
    {
        int N = 0;
        for (int p = 0; p < S.Ids.Num(); p++)
        {
            if (TmOf(p) == T && !IsDnf(p) && TmCountsAt(p, S.Map))
                N++;
        }
        return N;
    }

    // A new map: whoever is in no team takes an open spot, then the size every team is counted with is checked.
    void TmEnterMap()
    {
        if (S == nullptr || S.Mode != 2)
            return;
        TArray<int> Cols = TmCols();
        for (int p = 0; p < S.Ids.Num(); p++)
        {
            if (TmOf(p) != 0 || IsDnf(p))
                continue;
            int Best = 0;
            int BestN = 0;
            for (int c = 0; c < Cols.Num(); c++)
            {
                int N = TmHere(Cols[c]);
                if (N < S.TeamSize && (Best == 0 || N < BestN))
                {
                    Best = Cols[c];
                    BestN = N;
                }
            }
            if (Best == 0)
                break;
            S.Team[p] = Best;
            S.TeamFrom[p] = S.Map;
            CrLog("TEAMS " + RowName(p) + " takes an open spot in team " + CrI(Best) + " from map " + CrI(S.Map + 1));
            FString Join = CrSay(CrEll(RowName(p), 20) + " joins Team " + CrI(Best) + " from this map", CrEll(RowName(p), 14) + " joins Team " + CrI(Best));
            if (S.PendingLine != "")
                S.PendingLine += "\n" + Join;       // after the result of the last map
            else
                QueueChat(Join);
        }
        TmLatch();
    }

    // More players in a team than it is counted with (the host added one, somebody came back): every team is counted
    // with the new size, on the earlier maps too.
    void TmLatch()
    {
        if (S == nullptr || S.Mode != 2)
            return;
        TmRev++;
        TArray<int> Cols = TmCols();
        for (int c = 0; c < Cols.Num(); c++)
        {
            int N = TmHere(Cols[c]);
            int Fin = 0;
            for (int p = 0; p < S.Ids.Num(); p++)
            {
                if (TmOf(p) == Cols[c] && TmCountsAt(p, S.Map) && HasSplit(p, S.Map))
                    Fin++;
            }
            if (Fin > N)
                N = Fin;
            if (N > S.TeamSize)
            {
                CrLog("TEAMS size " + CrI(S.TeamSize) + " -> " + CrI(N) + " (team " + CrI(Cols[c]) + ")");
                S.TeamSize = N;
            }
        }
    }

    // Is this map in the totals? Closed, or left behind with somebody's time on it (manual runs).
    bool TmMapIn(int M)
    {
        if (MapDoneAt(M))
            return true;
        if (M == S.Map && M != TmForce)
            return false;
        for (int p = 0; p < S.Ids.Num(); p++)
        {
            if (TmCountsAt(p, M) && HasSplit(p, M))
                return true;
        }
        return false;
    }

    // Works all team times out again when something changed (the board asks five times a second).
    void TmCalc()
    {
        bool bSum = SettingsPage.CrSharedSum();
        if (TmRev == TmRevSeen && TmMapSeen == S.Map && bTmSumSeen == bSum)
            return;
        TmRevSeen = TmRev;
        TmMapSeen = S.Map;
        bTmSumSeen = bSum;
        TmVal.Empty();
        TmEst.Empty();
        TmTot.Empty();
        TmTotEst.Empty();
        TmMapsIn = 0;
        for (int i = 0; i < (CR_TEAMS_MAX + 1) * CR_STRIDE; i++)
        {
            TmVal.Add(0);
            TmEst.Add(0);
        }
        for (int t = 0; t <= CR_TEAMS_MAX; t++)
        {
            TmTot.Add(0);
            TmTotEst.Add(0);
        }
        TArray<int> Cols = TmCols();
        for (int m = 0; m < S.Order.Num() && m < CR_STRIDE; m++)
        {
            if (!TmMapIn(m))
                continue;
            TArray<int> Sum;
            TArray<int> Cnt;
            TArray<int> Long;
            for (int t = 0; t <= CR_TEAMS_MAX; t++)
            {
                Sum.Add(0);
                Cnt.Add(0);
                Long.Add(0);
            }
            for (int p = 0; p < S.Ids.Num(); p++)
            {
                int Ms = SplitOf(p, m);
                if (Ms <= 0 || !TmCountsAt(p, m))
                    continue;
                int T = TmOf(p);
                Sum[T] = Sum[T] + Ms;
                Cnt[T] = Cnt[T] + 1;
                if (Ms > Long[T])
                    Long[T] = Ms;
                Sum[0] = Sum[0] + Ms;           // 0 = everybody
                Cnt[0] = Cnt[0] + 1;
                if (Ms > Long[0])
                    Long[0] = Ms;
            }
            if (Cnt[0] == 0)
                continue;                       // nobody finished it: it does not count
            TmMapsIn++;
            float64 Avg = float64(Sum[0]) / float64(Cnt[0]);
            for (int c = 0; c < Cols.Num(); c++)
            {
                int T = Cols[c];
                int V = Long[T];
                bool bFill = false;
                if (bSum)
                {
                    int Miss = S.TeamSize - Cnt[T];
                    if (Miss < 0)
                        Miss = 0;
                    V = Sum[T] + Math::FloorToInt(Avg * float64(Miss) + 0.5);
                    bFill = Miss > 0;
                }
                else if (V == 0)
                {
                    V = Long[0];                // nobody of the team finished: the slowest time, never a free map
                    bFill = true;
                }
                TmVal[T * CR_STRIDE + m] = V;
                TmTot[T] = TmTot[T] + V;
                if (bFill)
                {
                    TmEst[T * CR_STRIDE + m] = 1;
                    TmTotEst[T] = 1;
                }
            }
        }
    }

    int TmMap(int T, int M)
    {
        TmCalc();
        int At = T * CR_STRIDE + M;
        return M >= 0 && M < CR_STRIDE && At < TmVal.Num() ? TmVal[At] : 0;
    }

    bool TmMapEst(int T, int M)
    {
        TmCalc();
        int At = T * CR_STRIDE + M;
        return M >= 0 && M < CR_STRIDE && At < TmEst.Num() && TmEst[At] != 0;
    }

    int TmTotal(int T)
    {
        TmCalc();
        return T < TmTot.Num() ? TmTot[T] : 0;
    }

    bool TmTotalEst(int T)
    {
        TmCalc();
        return T < TmTotEst.Num() && TmTotEst[T] != 0;
    }

    int TmMapsCounted()
    {
        TmCalc();
        return TmMapsIn;
    }

    // The map being played, with everybody's time so far. ADDED UP: a missing player runs along at the lobby average,
    // or a shorter team would look ahead until the map is over.
    int TmLive(int T)
    {
        int Sum = 0;
        int Cnt = 0;
        int Long = 0;
        int All = 0;
        int AllCnt = 0;
        for (int p = 0; p < S.Ids.Num(); p++)
        {
            if (!TmCountsAt(p, S.Map))
                continue;
            int V = SplitOf(p, S.Map);
            if (V <= 0)
            {
                if (IsDnf(p))
                    continue;
                V = PartialOf(p, S.Map) + LiveAccumOf(p);
            }
            All += V;
            AllCnt++;
            if (TmOf(p) != T)
                continue;
            Sum += V;
            Cnt++;
            if (V > Long)
                Long = V;
        }
        if (!SettingsPage.CrSharedSum())
            return Long;
        int Miss = S.TeamSize - Cnt;
        if (Miss > 0 && AllCnt > 0)
            Sum += Math::FloorToInt(float64(All) / float64(AllCnt) * float64(Miss) + 0.5);
        return Sum;
    }

    // Everybody of the team has left: it stays behind the teams that are still running.
    bool TmGone(int T)
    {
        for (int p = 0; p < S.Ids.Num(); p++)
        {
            if (TmOf(p) == T && !IsDnf(p))
                return false;
        }
        return true;
    }

    bool TmBefore(int A, int B)
    {
        bool bA = TmGone(A);
        bool bB = TmGone(B);
        if (bA != bB)
            return bB;
        return TmTotal(A) < TmTotal(B);
    }

    // Teams with the same total share a place.
    int TmPlace(int T)
    {
        TArray<int> Cols = TmCols();
        int N = 1;
        for (int c = 0; c < Cols.Num(); c++)
        {
            if (Cols[c] != T && TmBefore(Cols[c], T))
                N++;
        }
        return N;
    }

    TArray<int> TmOrder()
    {
        TArray<int> Out;
        TArray<int> Cols = TmCols();
        for (int c = 0; c < Cols.Num(); c++)
        {
            int At = Out.Num();
            for (int o = 0; o < Out.Num(); o++)
            {
                if (TmBefore(Cols[c], Out[o]))
                {
                    At = o;
                    break;
                }
            }
            Out.Insert(Cols[c], At);
        }
        return Out;
    }

    // The names of a team, always in the same order (by player id).
    FString TmNames(int T)
    {
        TArray<FString> Ids;
        TArray<FString> Names;
        for (int p = 0; p < S.Ids.Num(); p++)
        {
            if (TmOf(p) != T)
                continue;
            Ids.Add(S.Ids[p]);
            Names.Add(RowName(p));
        }
        return TmList(Ids, Names);
    }

    FString TmList(TArray<FString> Ids, TArray<FString> Names)
    {
        FString Out = "";
        TArray<int> Done;
        for (int n = 0; n < Ids.Num(); n++)
        {
            int Next = -1;
            for (int i = 0; i < Ids.Num(); i++)
            {
                if (!Done.Contains(i) && (Next < 0 || Ids[i] < Ids[Next]))
                    Next = i;
            }
            Done.Add(Next);
            Out += (Out.Len() > 0 ? ", " : "") + CrEll(Names[Next], 14);
        }
        return Out;
    }

    // The teams of the run that starts, unless chat already showed exactly these.
    FString TmLineupRun()
    {
        TArray<FString> Parts;
        TArray<int> Cols = TmCols();
        for (int c = 0; c < Cols.Num(); c++)
            Parts.Add("Team " + CrI(Cols[c]) + ": " + TmNames(Cols[c]));
        if (TmNames(0).Len() > 0)
            Parts.Add("No team: " + TmNames(0));
        FString L = CrWrap("", Parts);
        if (Tm == nullptr || L == Tm.Shown)
            return "";
        Tm.Shown = L;
        Tm.bNews = false;
        TmSave();
        return "\n" + L;
    }

    // First message of a run: what is played and what wins it.
    FString StartLine()
    {
        FString Short = S.bManual ? "Run started" : "Run started: " + CategoryName(S.Pool, S.bShuffled);
        FString L = S.bManual ? "Run started: times count from here on" : Short;
        if (S.Mode == 1)
            L += ". One team, one total time";
        else if (S.Mode == 2)
            L += ". Lowest team total wins" + TmLineupRun();
        else
            L += ". Lowest total time wins";
        return CrSay(L, Short);
    }

    // Player boxes during the countdown: at most 15 characters.
    FString TmBox(int T)
    {
        if (T <= 0)
            return "";
        if (TmMapsCounted() == 0)
            return "TEAM " + CrI(T);
        FString Time = CrTenth(TmTotal(T));
        FString Txt = "T" + CrI(T) + " " + CrI(TmPlace(T)) + ". " + Time;
        return Txt.Len() <= 15 ? Txt : "T" + CrI(T) + " " + Time;
    }

    FString TmMapLine(int M)
    {
        TmForce = M;                // a manual map is announced while it is still the current one
        TmRev++;
        int Best = 0;
        int BestMs = 0;
        TArray<FString> Parts;
        TArray<int> Ord = TmOrder();
        for (int o = 0; o < Ord.Num(); o++)
        {
            int T = Ord[o];
            if (TmGone(T) && !TmGone(Ord[0]))
            {
                Parts.Add("Team " + CrI(T) + " left");
                continue;
            }
            int Ms = TmMap(T, M);
            if (Ms > 0 && (BestMs == 0 || Ms < BestMs))
            {
                Best = T;           // fastest on this map: the headline
                BestMs = Ms;
            }
            FString L = CrI(TmPlace(T)) + ". Team " + CrI(T) + " " + CrSplit(Ms) + (TmMapEst(T, M) ? "*" : "");
            if (M > 0)
                L += ", total " + CrSplit(TmTotal(T)) + (TmTotalEst(T) ? "*" : "");
            Parts.Add(L);
        }
        TmForce = -1;
        TmRev++;
        if (Best == 0)
            return NoFinish(M);
        return CrSay(CrWrap(MapHead(M), Parts), CrEll(ShortAt(M), 12) + ": Team " + CrI(Best) + " " + CrSplit(BestMs));
    }

    void TmFinal(FString Reason)
    {
        FString Hdr = FinalHead(Reason);
        TArray<int> Ord = TmOrder();
        if (TmMapsCounted() == 0 || Ord.Num() == 0)
        {
            QueueChat(Hdr);
            return;
        }
        bool bTie = Ord.Num() > 1 && TmPlace(Ord[1]) == 1;
        if (bTie)
            Hdr += ". Tie at " + CrTime(TmTotal(Ord[0]));
        else
            Hdr += (Reason == "complete" ? ". Winner: Team " : ". In front: Team ") + CrI(Ord[0]) + " " + CrTime(TmTotal(Ord[0])) + (TmTotalEst(Ord[0]) ? "*" : "");
        FString Short = bTie ? "Tie at " + CrTime(TmTotal(Ord[0])) : (Reason == "complete" ? "Winner: Team " : "In front: Team ") + CrI(Ord[0]) + " " + CrSplit(TmTotal(Ord[0]));
        QueueChat(CrSay(Hdr, Short));
        if (!SettingsPage.CrChatStandings())
            return;
        bool bStar = false;
        for (int o = 0; o < Ord.Num(); o++)
        {
            int T = Ord[o];
            if (TmGone(T) && !TmGone(Ord[0]))
            {
                QueueChat(CrSay("Team " + CrI(T) + " left | " + TmNames(T), Short));     // its total is made of filled-in times
                continue;
            }
            bool bE = TmTotalEst(T);
            bStar = bStar || bE;
            QueueChat(CrSay(CrI(TmPlace(T)) + ". Team " + CrI(T) + " " + CrTime(TmTotal(T)) + (bE ? "*" : "") + " | " + TmNames(T), Short));
        }
        if (bStar)
            QueueChat(CrSay(SettingsPage.CrSharedSum() ? "* a missing player counts as the lobby average" : "* nobody of that team finished, so the slowest time counts", Short));
    }

    // ---- the TEAMS board: a column per team, a row per map, the total, then the players
    int TmBoardPlayers()
    {
        int Most = 1;
        TArray<int> Cols = TmCols();
        for (int c = 0; c < Cols.Num(); c++)
        {
            int N = 0;
            for (int p = 0; p < S.Ids.Num(); p++)
            {
                if (TmOf(p) == Cols[c])
                    N++;
            }
            if (N > Most)
                Most = N;
        }
        return Most > 8 ? 8 : Most;
    }

    void BuildTeamsBoard(APlayerController PC, float64 VW, float64 VH, float64 Margin, int Shape, int Maps, bool bCompact)
    {
        int NC = TmCols().Num();
        int NP = Shape - NC * 100;
        if (NC == 0)
            return;
        int RowSize = bCompact ? 9 : 10;
        float64 Step = bCompact ? 14.5 : 16.0;
        int Vis = Math::FloorToInt((VH * 0.72 - 56.0) / Step) - NP - 3;
        Vis = Math::Clamp(Vis, 4, 14);
        if (Maps > 0 && Maps < Vis)
            Vis = Maps;
        int NumRows = Vis + 3 + NP;             // header, maps, total, "players", players
        float64 CharPx = float64(RowSize) * 0.75;   // measured: about 0.66
        float64 LabPx = 16.0 * CharPx + 8.0;
        float64 ColPx = 17.0 * CharPx + 16.0;
        float64 W = 34.0 + LabPx + ColPx * float64(NC);
        if (W > VW * 0.62)
        {
            W = VW * 0.62;
            ColPx = (W - 34.0 - LabPx) / float64(NC);
        }
        TeamBarColW = Math::FloorToInt((ColPx - 16.0) / CharPx);
        float64 H = 30.0 + float64(NumRows) * Step + 26.0;
        TeamBar = Cast<UCrPanel>(WidgetBlueprint::CreateWidget(TSubclassOf<UUserWidget>(UCrPanel::StaticClass()), PC));
        if (TeamBar == nullptr)
            return;
        TeamBar.Build(float(VW - Margin - W), float(Margin), float(W), float(H), NumRows, bCompact ? 10 : 11, RowSize, float(Step));
        TeamBar.BuildGrid(NumRows, NC, float(12.0 + LabPx), float(ColPx), float(Step), RowSize, float(W));
        TeamBar.AddToViewport(66);
        TeamBar.SetVisibility(ESlateVisibility::Collapsed);
        TeamBarPlayers = Shape;
        TeamBarMaps = Maps;
        TeamBarVis = Vis;
        TeamBarLabW = 16;
    }

    void DrawTeamsBoard()
    {
        TArray<int> Cols = TmCols();
        if (TeamBar == nullptr || Cols.Num() == 0 || TeamBarPlayers != Cols.Num() * 100 + TmBoardPlayers())
            return;
        int NP = TmBoardPlayers();
        TeamBar.SetVisibility(ESlateVisibility::HitTestInvisible);
        int Count = S.Order.Num();
        int First = 0;
        if (Count > TeamBarVis)
            First = Math::Clamp(S.Map - Math::FloorToInt(float64(TeamBarVis) / 2.0), 0, Count - TeamBarVis);
        FString Head = "TEAMS";
        if (S.bActive)
            Head += "  MAP " + CrI(S.Map >= 0 ? S.Map + 1 : 0) + "/" + CrI(Count);
        Head += SettingsPage.CrSharedSum() ? "  ADDED TOGETHER" : "  SLOWEST PLAYER";
        if (S.Timing == 1)
            Head += "  LEVEL TIMES";
        TeamBar.SetLine(TeamBar.Title, CrEll(Head, 22 + Cols.Num() * 14), CrGold());
        TeamBar.SetLine(TeamBar.Rows[0], "MAP", CrGrey());
        bool bStar = false;
        int RT = 1 + TeamBarVis;
        TeamBar.SetLine(TeamBar.Rows[RT], "TOTAL", CrGreen());
        TeamBar.SetLine(TeamBar.Rows[RT + 1], "PLAYERS", CrGrey());
        for (int r = 0; r < TeamBarVis; r++)
        {
            int m = First + r;
            FLinearColor C = m == S.Map ? CrAccent() : (m < Count && TmMapIn(m) ? CrWhite() : CrDim());
            TeamBar.SetLine(TeamBar.Rows[1 + r], m < Count ? CrEll(CrI(m + 1) + " " + ShortAt(m), TeamBarLabW - 1) : "", C);
        }
        for (int r = 0; r < NP; r++)
            TeamBar.SetLine(TeamBar.Rows[RT + 2 + r], "", CrGrey());
        for (int c = 0; c < Cols.Num(); c++)
        {
            int T = Cols[c];
            FString Place = TmMapsCounted() > 0 ? CrI(TmPlace(T)) + ". " : "";
            TeamBar.SetCell(0, c, Place + "TEAM " + CrI(T), CrTeamCol(T));
            for (int r = 0; r < TeamBarVis; r++)
            {
                int m = First + r;
                FString Txt = "";
                FLinearColor C = CrDim();
                if (m < Count && TmMapIn(m))
                {
                    int V = TmMap(T, m);
                    Txt = V > 0 ? CrSplit(V) + (TmMapEst(T, m) ? "*" : "") : "--";
                    bStar = bStar || TmMapEst(T, m);
                    C = m == S.Map ? CrAccent() : CrWhite();
                }
                else if (m == S.Map && S.bActive)
                {
                    Txt = CrTenth(TmLive(T));
                    C = CrAccent();
                }
                else if (m < Count)
                    Txt = "--";
                TeamBar.SetCell(1 + r, c, Txt, C);
            }
            int Tot = TmTotal(T);
            if (S.bActive && S.Map >= 0 && !TmMapIn(S.Map))
                Tot += TmLive(T);
            TeamBar.SetCell(RT, c, CrTime(Tot) + (TmTotalEst(T) ? "*" : ""), CrGreen());
            TeamBar.SetCell(RT + 1, c, "", CrGrey());
            int R = 0;
            TArray<int> Who;
            for (int w = 0; w < S.Ids.Num() * 2; w++)
            {
                bool bGone = w >= S.Ids.Num();
                int q = bGone ? w - S.Ids.Num() : w;
                if (TmOf(q) == T && IsDnf(q) == bGone)
                    Who.Add(q);
            }
            for (int w = 0; w < Who.Num() && R < NP; w++)
            {
                int p = Who[w];
                if (R == NP - 1 && Who.Num() > NP)
                {
                    TeamBar.SetCell(RT + 2 + R, c, "+" + CrI(Who.Num() - R) + " more", CrGrey());
                    R++;
                    break;
                }
                int Ms = SplitOf(p, S.Map);
                if (Ms <= 0)
                    Ms = PartialOf(p, S.Map) + LiveAccumOf(p);
                FString Tail = IsDnf(p) ? "DNF" : (!TmCountsAt(p, S.Map) ? "next map" : (Ms > 0 ? CrSplit(Ms) : "--"));
                FLinearColor C = IsDnf(p) ? CrRed() : (HasSplit(p, S.Map) ? CrWhite() : CrAccent());
                TeamBar.SetCell(RT + 2 + R, c, CrEll(RowName(p), TeamBarColW - 1 - Tail.Len()) + " " + Tail, C);
                R++;
            }
            while (R < NP)
            {
                TeamBar.SetCell(RT + 2 + R, c, "", CrGrey());
                R++;
            }
        }
        FString Foot = SettingsPage.CrKeyBoardName() + " hide";
        if (bStar)
            Foot += SettingsPage.CrSharedSum() ? "   * with lobby average" : "   * slowest time";
        FString Out = TmNames(0);
        if (Out.Len() > 0)
            Foot += "   no team: " + CrEll(Out, 30);
        TeamBar.SetLine(TeamBar.Footer, Foot, CrGrey());
    }

    // ---- the TEAMS page (menu row TEAMS): sizes, shuffle, and who is in which team
    bool bTeamsOpen = false;
    UCrPanel TeamsPage;
    TArray<UTextBlock> TpLabel;
    TArray<UTextBlock> TpValue;
    UImage TpHover;
    int TpSel = 0;
    float64 TpNext = 0;
    FString TpNote = "";
    float64 TpNoteAt = 0;

    // The menu keeps its own choices: changing them must not rewrite the run that just ended.
    void SaveMenuPicks()
    {
        if (Tm == nullptr)
            return;
        Tm.MenuMode = ModeSel;
        Tm.MenuTimer = TimingSel;
        Tm.MenuMaps = MapsSel;
        TmSave();
    }

    bool TmLocked() { return S != nullptr && S.bActive; }

    FString TmMenuText()
    {
        if (ModeSel != 2)
            return "";
        if (Tm == nullptr)
            return "";
        return CrI(Tm.Num) + " teams, " + (Tm.Size == 0 ? "any size" : "up to " + CrI(Tm.Size) + " each");
    }

    int TpRows = 1;                 // player rows the page was built for

    void TpOpen()
    {
        if (ModeSel != 2)
            return;
        APlayerController PC = Gameplay::GetPlayerController(0);
        if (TeamsPage == nullptr && PC != nullptr)
            TpBuild(PC);
        if (TeamsPage == nullptr)
            return;
        bTeamsOpen = true;
        TpSel = 0;
        TpNote = "";
        TeamsPage.SetVisibility(ESlateVisibility::HitTestInvisible);
        TpRefresh();
    }

    void TpClose()
    {
        bTeamsOpen = false;
        if (TeamsPage != nullptr)
            TeamsPage.SetVisibility(ESlateVisibility::Collapsed);
        RefreshMenu();
    }

    void TpBuild(APlayerController PC)
    {
        FVector2D VS = WidgetLayout::GetViewportSize();
        float64 Sc = WidgetLayout::GetViewportScale();
        if (Sc <= 0.01)
            Sc = 1.0;
        int Lines = 4 + TpRows;
        float64 W = 640.0;
        float64 H = 46.0 + float64(Lines) * 24.0 + 44.0;
        TeamsPage = Cast<UCrPanel>(WidgetBlueprint::CreateWidget(TSubclassOf<UUserWidget>(UCrPanel::StaticClass()), PC));
        if (TeamsPage == nullptr)
            return;
        TeamsPage.bGameFont = true;
        TeamsPage.Build(float((VS.X / Sc - W) * 0.5), float((VS.Y / Sc - H) * 0.5), float(W), float(H), 0, 16, 12, 24.0);
        TeamsPage.SetLine(TeamsPage.Title, "TEAMS", CrGold());
        for (int r = 0; r < Lines; r++)
        {
            TpLabel.Add(TeamsPage.AddText("", 11, CrWhite(), 16, 48 + r * 24));
            TpValue.Add(TeamsPage.AddText("", 11, CrGrey(), 340, 48 + r * 24));
        }
        TpLabel.Add(TeamsPage.AddText("", 10, CrGrey(), 12, float(H) - 38));    // the info line
        TpHover = TeamsPage.AddRect(FLinearColor(0.45, 0.80, 0.85, 0.14), 8, 45, float(W) - 16, 22);
        TpLabel.Add(TeamsPage.AddText("", 10, CrGrey(), 12, float(H) - 20));    // the footer
        TeamsPage.AddToViewport(73);
    }

    void TpRow(int R, FString L, FString V, bool bSel, FLinearColor VC)
    {
        TeamsPage.SetLine(TpLabel[R], (bSel ? "> " : "  ") + L, bSel ? CrAccent() : CrWhite());
        TeamsPage.SetLine(TpValue[R], V, VC);
        if (bSel && TpHover != nullptr)
            Cast<UCanvasPanelSlot>(TpHover.Slot).SetPosition(FVector2D(8, 45 + R * 24));
    }

    // Rows: 0 number of teams, 1 players per team, 2 shuffle, then the players, then BACK.
    void TpRefresh()
    {
        AVholumeLevelGameState Gs = GetGs();
        if (!bTeamsOpen || TeamsPage == nullptr || Gs == nullptr || Tm == nullptr)
            return;
        bool bRun = TmLocked();
        int N = Gs.PlayerSyncDatas.Num();
        int Want = Math::Clamp(N, 1, CR_TP_LIST);
        APlayerController PC = Gameplay::GetPlayerController(0);
        if (Want != TpRows && PC != nullptr)
        {
            TeamsPage.RemoveFromParent();       // somebody came or went: the page gets the right height again
            TpLabel.Empty();
            TpValue.Empty();
            TpRows = Want;
            TpBuild(PC);
            if (TeamsPage == nullptr)
                return;
            TeamsPage.SetVisibility(ESlateVisibility::HitTestInvisible);
        }
        if (TpSel > 3 + N)
            TpSel = 3 + N;
        FLinearColor VC = bRun ? CrGrey() : CrGold();
        TpRow(0, bRun ? "NUMBER OF TEAMS (LOCKED)" : "NUMBER OF TEAMS", CrI(Tm.Num), TpSel == 0, VC);
        TpRow(1, bRun ? "PLAYERS PER TEAM (LOCKED)" : "PLAYERS PER TEAM", Tm.Size == 0 ? "No limit" : CrI(Tm.Size), TpSel == 1, VC);
        TpRow(2, bRun ? "SHUFFLE TEAMS (LOCKED)" : "SHUFFLE TEAMS", "", TpSel == 2, CrGrey());
        int Top = 0;
        if (N > TpRows)
            Top = Math::Clamp(TpSel - 3 - TpRows + 1, 0, N - TpRows);
        for (int r = 0; r < TpRows; r++)
        {
            int i = Top + r;
            if (i >= N)
            {
                TpRow(3 + r, "", "", false, CrGrey());
                TeamsPage.SetLine(TpLabel[3 + r], "", CrGrey());
                continue;
            }
            int64 Id = Gs.PlayerSyncDatas[i].PlayerIdentity.PlayerId;
            int Row = SaveRow(Id);
            FString Nm = bBoxOverride && Row >= 0 ? RowName(Row) : Gs.PlayerSyncDatas[i].PlayerIdentity.PlayerName;
            int T = bRun ? TmOf(Row) : TmPickOf(Id);
            FString V = T > 0 ? "Team " + CrI(T) : (bRun ? "No team" : "Not picked yet");
            if (bRun && T > 0 && S.Map >= 0 && !TmCountsAt(Row, S.Map))
                V += " from the next map";
            TpRow(3 + r, CrEll(Nm, 26), V, TpSel == 3 + i, CrTeamCol(T));
        }
        int Back = 3 + (N < TpRows ? N : TpRows);
        TpRow(Back, "BACK", "", TpSel == 3 + N, CrGrey());
        for (int r = Back + 1; r < 4 + TpRows; r++)
        {
            TeamsPage.SetLine(TpLabel[r], "", CrGrey());
            TeamsPage.SetLine(TpValue[r], "", CrGrey());
        }
        FString Info = "";
        FLinearColor IC = CrGrey();
        if (Gameplay::GetRealTimeSeconds() < TpNoteAt)
        {
            Info = TpNote;
            IC = CrGold();
        }
        else if (!bRun && TmPicked(Gs, 0, 0) > 0)
            Info = "Players can type \"team 1\" or \"team 2\" in chat";
        else if (!bRun)
        {
            TArray<int> Plan = TmPlan(Gs);
            int Lo = 999;
            int Hi = 0;
            FString Sizes = "";
            for (int t = 1; t <= Tm.Num; t++)
            {
                int C = TmCountIn(Plan, t);
                Sizes += (t > 1 ? " v " : "") + CrI(C);
                if (C > 0 && C < Lo)
                    Lo = C;
                if (C > Hi)
                    Hi = C;
            }
            Info = "Starts as " + Sizes;
            int Left = TmCountIn(Plan, 0);
            if (Left > 0)
                Info += ", " + CrI(Left) + " without a spot";
            if (Hi > Lo && SettingsPage.CrSharedSum())
                Info += ". Smaller teams: lobby average added";
            else if (Hi > Lo)
            {
                Info += ". Bigger teams have it harder";
                IC = CrGold();
            }
        }
        TeamsPage.SetLine(TpLabel[4 + TpRows], Info, IC);
        TeamsPage.SetLine(TpLabel[5 + TpRows], SettingsPage.CrKeyMenuName() + " back   Up/Down choose   F8 change", CrGrey());
    }

    void TpSay(FString V)
    {
        TpNote = V;
        TpNoteAt = Gameplay::GetRealTimeSeconds() + 3.0;
    }

    void TpPoll(APlayerController PC)
    {
        AVholumeLevelGameState Gs = GetGs();
        if (Gs == nullptr)
            return;
        int Last = 3 + Gs.PlayerSyncDatas.Num();
        bool bDo = false;
        if (KeyEdge(PC, EKeys::Down, bKeyDown))
        {
            TpSel = TpSel >= Last ? 0 : TpSel + 1;
            bDo = true;
        }
        if (KeyEdge(PC, EKeys::Up, bKeyUp))
        {
            TpSel = TpSel <= 0 ? Last : TpSel - 1;
            bDo = true;
        }
        if (KeyEdge(PC, EKeys::F8, bKeyF8))
        {
            if (TpSel >= Last)
            {
                TpClose();
                return;
            }
            TpAct(Gs);
            bDo = true;
        }
        float64 Now = Gameplay::GetRealTimeSeconds();
        if (bDo || Now >= TpNext)
        {
            TpNext = Now + 0.5;         // chat picks and new players show up by themselves
            TpRefresh();
        }
    }

    void TpAct(AVholumeLevelGameState Gs)
    {
        bool bRun = TmLocked();
        if (TpSel < 3)
        {
            if (bRun)
            {
                TpSay("Locked during a run");
                return;
            }
            if (TpSel == 0)
                Tm.Num = Tm.Num >= CR_TEAMS_MAX ? 2 : Tm.Num + 1;
            else if (TpSel == 1)
            {
                Tm.Size = Tm.Size == 0 ? 2 : (Tm.Size >= 4 ? 0 : Tm.Size + 1);
                TmTrim(Gs);
            }
            else
                TmShuffle(Gs);
            TmSave();
            return;
        }
        int64 Id = Gs.PlayerSyncDatas[TpSel - 3].PlayerIdentity.PlayerId;
        if (!bRun)
        {
            // the next team with room, after the last one "not picked"
            int T = TmPickOf(Id) + 1;
            while (T <= Tm.Num && Tm.Size > 0 && TmPicked(Gs, T, Id) >= Tm.Size)
                T++;
            TmSetPick(Id, T > Tm.Num ? 0 : T);
            return;
        }
        // during a run only somebody who does not count yet, from the next map
        TmPlaceLate(SaveRow(Id));
    }

    // Smaller teams: whoever does not fit any more has to pick again.
    void TmTrim(AVholumeLevelGameState Gs)
    {
        TArray<int> Count;
        for (int t = 0; t <= CR_TEAMS_MAX; t++)
            Count.Add(0);
        for (int i = 0; i < Gs.PlayerSyncDatas.Num() && Tm.Size > 0; i++)
        {
            int64 Id = Gs.PlayerSyncDatas[i].PlayerIdentity.PlayerId;
            int T = TmPickOf(Id);
            Count[T] = Count[T] + 1;
            if (T > 0 && Count[T] > Tm.Size)
                TmSetPick(Id, 0);
        }
    }

    void TmPlaceLate(int Row)
    {
        if (Row < 0 || S == nullptr || S.Mode != 2)
            return;
        if (S.Map < 0 || (TmOf(Row) > 0 && TmCountsAt(Row, S.Map)))
        {
            TpSay("Teams are locked during a run");
            return;
        }
        TArray<int> Cols = TmCols();
        int T = 0;
        for (int c = Cols.Num() - 1; c >= 0; c--)
        {
            if (Cols[c] > TmOf(Row))
                T = Cols[c];
        }
        S.Team[Row] = T;
        S.TeamFrom[Row] = S.Map + 1;
        TmRev++;
        SaveSession();
        CrLog("TEAMS host puts " + RowName(Row) + " in team " + CrI(T) + " from map " + CrI(S.Map + 2));
    }

    void RecordSplit(int Row, int M, int MsIn)
    {
        if (S == nullptr || Row < 0 || M < 0 || M >= CR_STRIDE || MsIn <= 0)
        {
            CrLog("SPLIT rejected row " + CrI(Row) + " map " + CrI(M) + " ms " + CrI(MsIn));
            return;
        }
        int Ms = MsIn;
        int At = Row * CR_STRIDE + M;
        while (S.Splits.Num() <= At)
            S.Splits.Add(0);
        if (S.Splits[At] != 0)
        {
            CrLog("SPLIT dup row " + CrI(Row) + " map " + CrI(M) + " kept " + CrI(S.Splits[At]) + " new " + CrI(Ms));
            return;
        }
        // Time already spent on this map before (left unfinished once, now finished): the split
        // takes it over from the carry, so the split shows everything and the total never doubles.
        int Part = PartialOf(Row, M);
        if (Part > 0)
        {
            if (S.Timing == 0)
            {
                Ms += Part;
                if (Row < S.Carry.Num())
                {
                    S.Carry[Row] = S.Carry[Row] - Part;
                    if (S.Carry[Row] < 0)
                        S.Carry[Row] = 0;
                }
            }
            if (At < S.Partials.Num())
                S.Partials[At] = 0;
            CrLog("SPLIT fold partial row " + CrI(Row) + " map " + CrI(M + 1) + " partial " + CrI(Part));
        }
        EnsureRowArrays(Row);
        S.Splits[At] = Ms;
        TmRev++;
        S.Locked[Row] = S.Locked[Row] + Ms;
        S.Banked[Row] = 0;
        CrLog("SPLIT ok row " + CrI(Row) + " map " + CrI(M + 1) + " ms " + CrI(Ms) + " locked " + CrI(S.Locked[Row]));
        SaveSession();
        CheckMapClosed();
    }

    bool IsDnf(int Row)
    {
        return S != nullptr && Row >= 0 && Row < S.Flags.Num() && (S.Flags[Row] & CR_F_DNF) != 0;
    }

    bool IsLate(int Row)
    {
        return S != nullptr && Row >= 0 && Row < S.Flags.Num() && (S.Flags[Row] & CR_F_LATE) != 0;
    }

    void MarkDnf(int Row, bool bOn)
    {
        if (S == nullptr || Row < 0 || Row >= S.Flags.Num())
            return;
        if (bOn)
        {
            if ((S.Flags[Row] & CR_F_DNF) == 0)
            {
                S.Flags[Row] = S.Flags[Row] + CR_F_DNF;
                SaveSession();
            }
        }
        else if ((S.Flags[Row] & CR_F_DNF) != 0)
        {
            S.Flags[Row] = S.Flags[Row] - CR_F_DNF;
            SaveSession();
        }
    }

    // The game's own completion signal (the check Shuffle% uses): on a lap map the finish trigger
    // fires EndTimer on every lap and writes LastLevelTimer / LastCompletionStatTime. The replicated
    // IsFinished can be cleared by the lap loop before the 10 Hz player sync carries it, so it is not
    // a reliable finish edge on Racetrack. Host player only: the GameInstance timer is local.
    void PollLapFinish(AVholumeLevelGameState Gs)
    {
        if (S == nullptr || !S.bActive || S.Map < 0 || S.Map >= S.Order.Num())
            return;
        if (!IsLapMap())
            return;
        UNewVholumeGameInstance GI = GetGI();
        if (GI == nullptr)
            return;
        float64 Lt = GI.LastLevelTimer.GetTotalSeconds();
        float64 St = GI.LastCompletionStatTime;
        if (FinBaseMap != S.Map)
        {
            FinBaseMap = S.Map;
            FinBaseLt = Lt;
            FinBaseStat = St;
            CrLog("FIN BASE map " + CrI(S.Map + 1) + " level " + CrNum(Lt) + " stat " + CrNum(St) + " lapmode " + CrB(GI.bIsLapMode));
            return;
        }
        if (Lt == FinBaseLt && St == FinBaseStat)
            return;
        FinBaseLt = Lt;
        FinBaseStat = St;
        CrLog("FIN SIGNAL level " + CrNum(Lt) + " stat " + CrNum(St));
        int Row = LocalRunnerRow(Gs);
        if (Row < 0)
        {
            CrLog("FIN SIGNAL ignored: no local runner row");
            return;
        }
        if (HasSplit(Row, S.Map))
        {
            CrLog("FIN SIGNAL row " + CrI(Row) + " already split");
            return;
        }
        int Attempt = LiveAttemptOf(Row);
        int Ms = CrMs(Lt);
        if (Ms <= 0)
            Ms = Attempt;
        int Bank = Row < S.Banked.Num() ? S.Banked[Row] : 0;
        CrLog("FIN SIGNAL row " + CrI(Row) + " map " + CrI(S.Map + 1) + " use " + CrI(Ms) + " attempt " + CrI(Attempt) + " bank " + CrI(Bank));
        RecordSplit(Row, S.Map, Bank + Ms);
    }

    UNewVholumeGameInstance GetGI()
    {
        return Cast<UNewVholumeGameInstance>(Gameplay::GetGameInstance());
    }

    bool IsLapMap()
    {
        return S != nullptr && S.Map >= 0 && S.Map < S.Order.Num() && CrIsLap(S.CurMap);
    }

    // The row of the player on this machine (the host in a lobby, the only player in single player).
    int LocalRunnerRow(AVholumeLevelGameState Gs)
    {
        if (Gs == nullptr)
            return -1;
        for (int k = 0; k < Runners.Num(); k++)
        {
            if (Gs.IsLocalMulticastTarget(Runners[k].Id))
                return Runners[k].Row;
        }
        return -1;
    }

    FString RowName(int Row)
    {
        if (S != nullptr && Row >= 0 && Row < S.Names.Num() && S.Names[Row].Len() > 0)
            return S.Names[Row];
        return "row " + CrI(Row);
    }

    // ---- map flow ------------------------------------------------------------------------------
    void CheckMapClosed()
    {
        if (S == nullptr || !S.bActive || S.Map < 0 || S.Map >= S.Order.Num())
            return;
        if (S.Map >= S.MapDone.Num() || S.MapDone[S.Map] != 0)
            return;
        if (bSwitchWait)
            return;
        if (bHold && HoldStage == 0)
            return;                         // the map has not started: TickHold decides who is missing
        float64 Now = Gameplay::GetRealTimeSeconds();
        float64 Since = Now - MapEnteredAt;
        int Seen = 0;
        int Need = 0;
        for (int k = 0; k < Runners.Num(); k++)
        {
            if (!Runners[k].bSeen)
                continue;
            Seen++;
            if (IsDnf(Runners[k].Row) || LateForMap(Runners[k].Row) || !TmCountsAt(Runners[k].Row, S.Map))
                continue;
            Need++;
        }
        FString Why = "";
        if (Since < 3.0)
            Why = "load grace";             // let everyone load in first
        else
        {
            // a roster player who has not appeared on this level yet may still be loading: wait for
            // them, but never more than 20 s (they may have left)
            if (Since < 20.0)
            {
                for (int p = 0; p < S.Ids.Num(); p++)
                {
                    if (IsDnf(p) || LateForMap(p) || !TmCountsAt(p, S.Map))
                        continue;
                    if (LiveOf(p) < 0)
                    {
                        Why = "waiting for " + RowName(p) + " to load";
                        break;
                    }
                }
            }
            else
            {
                // gone from this level for a whole map: DNF, so the next maps do not wait 20 s again
                for (int p = 0; p < S.Ids.Num(); p++)
                {
                    if (!IsDnf(p) && !LateForMap(p) && LiveOf(p) < 0)
                        MarkDnf(p, true);
                }
            }
            if (Why == "")
            {
                for (int k = 0; k < Runners.Num(); k++)
                {
                    if (!Runners[k].bSeen)
                        continue;
                    int Row = Runners[k].Row;
                    if (IsDnf(Row) || LateForMap(Row) || !TmCountsAt(Row, S.Map))
                        continue;
                    if (Runners[k].bSpectating)
                        continue;               // a spectator never gets a split
                    if (!HasSplit(Row, S.Map))
                    {
                        // (no idle-DNF cap: a player who is in the level is waited for; the host can STOP the run.
                        // A reset clears bStarted, so an idle-time rule wrongly closed maps under running players.)
                        Why = "no split: " + Runners[k].Name;
                        break;
                    }
                }
            }
            if (Why == "" && Seen == 0 && Since < 20.0)
                Why = "nobody seen";
        }
        if (Why != "")
        {
            // why the map is not closing yet, when the reason changes and every 15 s (log, not chat):
            // a line every 2 s pushed the start of a long run out of the log
            if (Why != LastMapWhy || Now >= NextMapLog)
            {
                LastMapWhy = Why;
                NextMapLog = Now + 15.0;
                CrLog("MAP WAIT " + CrShort(S.CurMap) + " map " + CrI(S.Map + 1) + " since " + CrNum(Since) + " seen " + CrI(Seen) + " need " + CrI(Need) + ": " + Why);
            }
            return;
        }
        CrLog("MAP READY " + CrShort(S.CurMap) + " map " + CrI(S.Map + 1) + " since " + CrNum(Since) + " seen " + CrI(Seen) + " need " + CrI(Need));
        BeginMapClose();
    }

    void BeginMapClose()
    {
        if (S == nullptr || S.Map < 0 || S.Map >= S.MapDone.Num())
            return;
        if (S.MapDone[S.Map] != 0)
            return;
        S.MapDone[S.Map] = 1;
        TmLatch();
        FString Line = SettingsPage.CrChatStandings() ? BuildMapLine(S.Map) : "";
        CrLog("MAP CLOSE " + CrShort(S.Order[S.Map]) + " map " + CrI(S.Map + 1) + " line: " + Line);
        SaveSession();
        if (S.bManual)
        {
            S.PendingLine = Line;   // sent at the start of the next map, like the start line rule
            SaveSession();
            return;                 // manual: no map control
        }
        bool bLast = S.Map >= S.Order.Num() - 1;
        if (bLast)
        {
            FinishRun("complete");
            return;
        }
        // wait for the game's end-of-level leaderboard (Shuffle% rule), lap map: lap restart first
        bSwitchWait = true;
        SwitchAt = Gameplay::GetRealTimeSeconds();
        bLbSeen = false;
        LbSeenAt = 0;
        bLapRestarted = false;
        LapRestartAt = 0;
        bLapWait = CrIsLap(S.CurMap);
        CrLog("SWITCH WAIT lap " + CrB(bLapWait) + " next " + CrShort(S.Order[S.Map + 1]));
        S.PendingLine = Line;
        SaveSession();
    }

    void TickSwitch(float64 Now)
    {
        if (!bSwitchWait)
            return;
        float64 T = Now - SwitchAt;
        if (bLapWait)
        {
            // Lap map: the game's own lap restart clears the finished state, then leave a moment later.
            if (!bLapRestarted && T >= 0.25)
            {
                ANewParkourCharacter Pc = Cast<ANewParkourCharacter>(Gameplay::GetPlayerCharacter(0));
                if (Pc != nullptr)
                    Pc.BeginNewRunFromStart();
                CrLog("SWITCH lap restart " + (Pc != nullptr ? "ok" : "no character") + " at " + CrNum(T));
                bLapRestarted = true;
                LapRestartAt = T;
            }
            if (bLapRestarted && T >= LapRestartAt + 0.3)
            {
                bSwitchWait = false;
                CrLog("SWITCH lap travel at " + CrNum(T));
                TravelNext();
            }
            return;
        }
        if (!bLbSeen && LeaderboardOnScreen())
        {
            bLbSeen = true;
            LbSeenAt = T;
            CrLog("SWITCH leaderboard seen at " + CrNum(T));
        }
        if ((bLbSeen && T >= LbSeenAt + 0.25) || T >= 8.0)
        {
            bSwitchWait = false;
            CrLog("SWITCH travel at " + CrNum(T) + (bLbSeen ? " after leaderboard" : " timeout"));
            TravelNext();
        }
    }

    bool LeaderboardOnScreen()
    {
        TArray<UUserWidget> Widgets;
        Widget::GetAllWidgetsOfClass(Widgets, UUserWidget::StaticClass(), false);
        for (int i = 0; i < Widgets.Num(); i++)
        {
            UUserWidget W = Widgets[i];
            if (W != nullptr && W.IsInViewport() && W.IsVisible() && W.GetClass().GetName().ToString().Contains("Leaderboard"))
                return true;
        }
        return false;
    }

    // Sends everyone to the next map on the list.
    void TravelNext()
    {
        if (S == nullptr || !S.bActive)
            return;
        int Next = S.Map + 1;
        if (Next < 0 || Next >= S.Order.Num())
        {
            FinishRun("complete");
            return;
        }
        LoadMap(Next);
    }

    // Loads one map of the run list. The game's own map command is tried first (normal behaviour,
    // same announcements as /map). When it refuses - a map that is not open on the host's save - the
    // level is loaded directly instead (the call Shuffle% uses): locked maps load fine, the mod
    // never checks or changes unlocks and never skips a map.
    void LoadMap(int At)
    {
        if (S == nullptr || At < 0 || At >= S.Order.Num())
            return;
        FString Fb;
        FString MapName = CrAssetName(S.Order[At]);
        float64 Now = Gameplay::GetRealTimeSeconds();
        if (ChatMap_HostExecute(EMapChangeRequestKind::Map, MapName, "", Fb))
        {
            CrLog("MAP CALL ChatMap_HostExecute " + MapName + " -> true");
            ProbeNote("travel " + CrShort(S.Order[At]));
            bOpenWait = true;
            bOpenChat = false;
            OpenWaitAt = Now + 10.0;
            OpenWaitMap = S.Order[At];
            return;
        }
        CrLog("MAP CALL ChatMap_HostExecute " + MapName + " -> false (" + Fb + ")");
        CrLog("MAP CALL direct OpenLevel " + S.Order[At]);
        ProbeNote("travel direct " + CrShort(S.Order[At]) + " (" + Fb + ")");
        // In a lobby a plain OpenLevel moves only the host and drops everybody else: travel together.
        AVholumeLevelGameState GsT = GetGs();
        if (GsT != nullptr && GsT.PlayerSyncDatas.Num() > 1)
        {
            CrLog("MAP CALL servertravel " + S.Order[At] + " (" + CrI(GsT.PlayerSyncDatas.Num()) + " players)");
            System::ExecuteConsoleCommand("servertravel " + S.Order[At]);
        }
        else
            Gameplay::OpenLevel(FName(S.Order[At]), true, "");
        bOpenWait = true;
        bOpenChat = true;
        OpenWaitAt = Now + 10.0;
        OpenWaitMap = S.Order[At];
    }

    void FirePendingStart()
    {
        bPendingStart = false;
        FString LineInfo = "";
        if (S != nullptr)
            LineInfo = " line: " + S.PendingLine;
        CrLog("MAP START line" + LineInfo);
        if (S != nullptr && S.PendingLine != "")
        {
            QueueChat(S.PendingLine);
            S.PendingLine = "";
            SaveSession();
        }
    }

    // ---- hold + countdown (spec A) ---------------------------------------------------------------
    // AUTO only: at every start and map change, once the level is loaded and the roster is in,
    // freeze everyone, restart the level for everyone, run the game's countdown (chat lines and
    // box totals during it), then unfreeze at GO. Never in manual mode.
    // COUNTDOWN OFF (settings): no hold, no freeze, no countdown at all - the map just plays; the
    // pending line (start line / standings) is still sent once at the start of the map.
    void BeginHold()
    {
        if (S == nullptr || S.bManual)
            return;
        if (SettingsPage.CrCountdown() <= 0)
        {
            // no GO: the clocks must start clean here too (a run can start on a map that is
            // already loaded, with a clock that has been running for minutes)
            RestartEveryone();
            GoRestartAt = Gameplay::GetRealTimeSeconds();
            for (int k = 0; k < Runners.Num(); k++)
            {
                Runners[k].Attempt = 0;
                Runners[k].bStarted = false;
                Runners[k].bSawFinished = false;
            }
            SendHoldChat();
            CrLog("HOLD off (countdown off) map " + CrI(S.Map + 1));
            return;
        }
        bHold = true;
        HoldStage = 0;
        bStartNow = false;
        bWaitTold = false;
        HoldAt = Gameplay::GetRealTimeSeconds();
        Held.Empty();
        CrLog("HOLD begin map " + CrI(S.Map + 1));
    }

    // On this level and in the lobby right now.
    bool IsHere(int Row)
    {
        int K = LiveOf(Row);
        return K >= 0 && Runners[K].bSeen;
    }

    // SHARED map start: the one team board shows the team total while everyone loads in
    // (during the countdown, or for a few seconds when the countdown is off).
    void AutoTeamBoard()
    {
        if (S == nullptr || S.Mode == 0)
            return;
        float64 Now = Gameplay::GetRealTimeSeconds();
        int C = SettingsPage.CrCountdown();
        BoardAutoAt = Now + (C > 0 ? float64(C) + 1.0 : 6.0);
        if (bBoardOpen)
            return;                 // already open (a key or the run end): leave it alone
        bBoardAuto = true;
        bBoardOpen = true;
        DrawBoard();
        NextBoard = Now + 0.2;
    }

    void TickHold(AVholumeLevelGameState Gs, float64 Now)
    {
        if (!bHold || S == nullptr || S.bManual || Gs == nullptr)
            return;
        if (HoldStage == 0)
        {
            if (S.Map < 0 || S.Map >= S.Order.Num() || !CrMapIs(S.Order[S.Map], Level))
                return;                              // not on the held map (yet)
            float64 Since = Now - MapEnteredAt;
            if (Since < 1.0)
                return;                              // let the level load and everyone spawn
            FString Missing = "";
            for (int p = 0; p < S.Ids.Num(); p++)
            {
                if (IsDnf(p) || LateForMap(p) || IsHere(p))
                    continue;
                Missing += (Missing.Len() > 0 ? ", " : "") + RowName(p);
            }
            bool bMissing = Missing.Len() > 0;
            // Never freeze while the end screen is still opening (the game would take that as
            // "continue" to the next level).
            bool bLb = LeaderboardOnScreen();
            if (bLb && Since < CR_WAITMAX)
                return;                              // never freeze under the end screen
            if (bMissing && Since < CR_WAITMAX && !bStartNow)
            {
                if (Since >= 6.0 && !bWaitTold)
                {
                    bWaitTold = true;                // one line, only when it takes longer than a normal load
                    CrLog("HOLD waiting for " + Missing);
                    QueueChat("Waiting for " + CrEll(Missing, 50) + ", a minute at most\tWaiting for " + CrEll(Missing, 18));
                }
                return;
            }
            if (bMissing)
            {
                // still not here: DNF until they are back, so later maps do not wait for them again
                CrLog("HOLD starts without " + Missing + (bStartNow ? " (host)" : " (time)"));
                for (int p = 0; p < S.Ids.Num(); p++)
                {
                    if (!IsDnf(p) && !LateForMap(p) && !IsHere(p))
                        MarkDnf(p, true);
                }
            }
            for (int i = 0; i < Gs.PlayerSyncDatas.Num(); i++)
            {
                int64 Id = Gs.PlayerSyncDatas[i].PlayerIdentity.PlayerId;
                Gs.SetPlayerFrozen(Id, true);
                Held.Add(Id);
            }
            RestartEveryone();
            // Spec A: this restart is ours, not a player's reset. Their level timers are back at 0
            // and nothing from before GO may stay in the attempt.
            for (int k = 0; k < Runners.Num(); k++)
            {
                Runners[k].Attempt = 0;
                Runners[k].bStarted = false;
                Runners[k].bSawFinished = false;
            }
            Gs.StartCountdown(SettingsPage.CrCountdown());
            SendHoldChat();
            HoldStage = 1;
            HoldAt = Now;
            NextBox = 0;
            System::SetTimer(this, n"BoxFrame", 0.001, false);
            CrLog("HOLD frozen " + CrI(Held.Num()) + " since " + CrNum(Since) + (bMissing ? " roster timeout" : "") + (bLb ? " leaderboard still up" : ""));
            return;
        }
        BoxTick(Gs, Now);                            // spec F: totals in the boxes during the countdown
        if (Now >= HoldAt + float64(SettingsPage.CrCountdown()))
        {
            // Spec G1: only time from GO counts - restart every level timer at GO and throw away
            // every hold sample, so a player who moved early still starts at 0.
            for (int i = 0; i < Held.Num(); i++)
            {
                if (!Gs.IsPlayerFrozenConfirmed(Held[i]))
                    CrLog("HOLD not confirmed by " + RowName(SaveRow(Held[i])) + " (their game never answered the freeze)");
            }
            RestartEveryone();
            GoRestartAt = Now;
            for (int k = 0; k < Runners.Num(); k++)
            {
                Runners[k].Attempt = 0;
                Runners[k].bStarted = false;
                Runners[k].bSawFinished = false;
                Runners[k].bPrevSet = false;     // the GO restart is ours, not a player reset
                Runners[k].bGoWait = true;       // ignore the stale clock until it reads ~0
            }
            ReleaseHold(Gs, "go");
            GoCheckAt = Now + 5.0;
        }
    }

    // The chat line of a held start: the start line, or the standings of the map that just ended.
    void SendHoldChat()
    {
        if (S == nullptr || S.PendingLine == "")
            return;
        CrLog("HOLD chat " + S.PendingLine);
        QueueChat(S.PendingLine);
        S.PendingLine = "";
        SaveSession();
    }

    void ReleaseHold(AVholumeLevelGameState Gs, FString Why)
    {
        // an auto-opened board (SHARED map start) hides at GO / on the next level, never at run end
        if (bBoardAuto && Why != "run end")
        {
            bBoardAuto = false;
            if (bBoardOpen)
            {
                bBoardOpen = false;
                HideBoard();
            }
        }
        if (!bHold)
            return;
        for (int i = 0; i < Held.Num(); i++)
        {
            if (Gs != nullptr)
                Gs.SetPlayerFrozen(Held[i], false);
        }
        Held.Empty();
        RestoreBoxes(Gs, Why);
        bHold = false;
        HoldStage = 0;
        CrLog("HOLD release " + Why);
    }

    // ---- player-box totals (spec F) --------------------------------------------------------------
    // Only during the held countdown: the replicated name slot shows the player's total (with
    // their placement), rewritten a few times so it sticks; real names come back at GO.
    void BoxTick(AVholumeLevelGameState Gs, float64 Now)
    {
        if (Gs == nullptr || S == nullptr || Now < NextBox)
            return;
        NextBox = Now + 0.5;
        TArray<int> Ord = OrderedRows();
        BoxIds.Empty();
        BoxTexts.Empty();
        bool bWas = bBoxOverride;
        // Spec MODE SHARED: the boxes show the team total instead of the per-player totals.
        FString TeamTxt = "";
        if (S.Mode == 1)
            TeamTxt = "TEAM " + CrTenth(TeamTotal());
        for (int i = 0; i < Gs.PlayerSyncDatas.Num(); i++)
        {
            int Row = SaveRow(Gs.PlayerSyncDatas[i].PlayerIdentity.PlayerId);
            if (Row < 0)
                continue;
            if (Row >= S.Names.Num() || S.Names[Row].Len() == 0)
                continue;                   // no known real name: never overwrite the slot
            if (S.Mode == 1)
            {
                SetBox(Gs, i, TeamTxt);
                bBoxOverride = true;
                continue;
            }
            if (S.Mode == 2)
            {
                FString TmTxt = TmBox(TmOf(Row));
                if (TmTxt.Len() > 0)
                {
                    SetBox(Gs, i, TmTxt);
                    bBoxOverride = true;
                }
                continue;
            }
            int Pos = 1;
            for (int o = 0; o < Ord.Num(); o++)
            {
                if (Ord[o] == Row)
                {
                    Pos = o + 1;
                    break;
                }
            }
            FString T = CrTenth(TotalOf(Row));
            FString Txt = f"{Pos}. " + T;
            if (Txt.Len() > 15)
                Txt = T;
            SetBox(Gs, i, Txt);
            bBoxOverride = true;
        }
        if (!bWas && bBoxOverride)
            CrLog("BOX totals on");
    }

    void SetBox(AVholumeLevelGameState Gs, int I, FString Txt)
    {
        Gs.PlayerSyncDatas[I].PlayerIdentity.PlayerName = Txt;
        BoxIds.Add(Gs.PlayerSyncDatas[I].PlayerIdentity.PlayerId);
        BoxTexts.Add(Txt);
    }

    // The game writes the real names back about ten times a second: put ours in again every frame, or the boxes flicker.
    UFUNCTION()
    void BoxFrame()
    {
        if (!bHold || HoldStage != 1)
            return;
        AVholumeLevelGameState Gs = GetGs();
        if (Gs != nullptr && bBoxOverride)
        {
            for (int i = 0; i < Gs.PlayerSyncDatas.Num(); i++)
            {
                for (int b = 0; b < BoxIds.Num(); b++)
                {
                    if (BoxIds[b] == Gs.PlayerSyncDatas[i].PlayerIdentity.PlayerId)
                    {
                        Gs.PlayerSyncDatas[i].PlayerIdentity.PlayerName = BoxTexts[b];
                        break;
                    }
                }
            }
        }
        System::SetTimer(this, n"BoxFrame", 0.001, false);
    }

    void RestoreBoxes(AVholumeLevelGameState Gs, FString Why)
    {
        if (!bBoxOverride)
            return;
        if (Gs != nullptr && S != nullptr)
        {
            for (int i = 0; i < Gs.PlayerSyncDatas.Num(); i++)
            {
                int Row = SaveRow(Gs.PlayerSyncDatas[i].PlayerIdentity.PlayerId);
                if (Row >= 0 && Row < S.Names.Num() && S.Names[Row].Len() > 0)
                    Gs.PlayerSyncDatas[i].PlayerIdentity.PlayerName = S.Names[Row];
            }
        }
        bBoxOverride = false;
        CrLog("BOX restore (" + Why + ")");
    }

    // ---- run control ---------------------------------------------------------------------------
    void RestartEveryone()
    {
        AVholumeLevelGameState Gs = GetGs();
        if (Gs == nullptr)
            return;
        for (int i = 0; i < Gs.PlayerSyncDatas.Num(); i++)
            Gs.RestartPlayerRun(Gs.PlayerSyncDatas[i].PlayerIdentity.PlayerId);
    }

    // Returns a shuffled copy (parameters are read-only in this AngelScript build).
    TArray<FString> ShuffledMaps(TArray<FString> In)
    {
        TArray<FString> A = In;
        for (int i = A.Num() - 1; i > 0; i--)
        {
            int j = Math::RandRange(0, i);
            FString T = A[i];
            A[i] = A[j];
            A[j] = T;
        }
        return A;
    }

    FString CategoryName(int Pool, bool bShuffled)
    {
        return (Pool == 0 ? "Main" : "B-sides") + (bShuffled ? ", shuffled" : "");
    }

    // AUTO: the mod holds the map list and moves the lobby.
    void StartRun(int Pool, bool bShuffled)
    {
        if (ModeSel == 2 && !TmReady())
            return;
        if (S != nullptr && S.bActive)
            FinishRun("replaced");      // never lose the standings of the run being replaced
        ReleaseHold(GetGs(), "new run");
        UCrSession N = Cast<UCrSession>(Gameplay::CreateSaveGameObject(TSubclassOf<USaveGame>(UCrSession::StaticClass())));
        if (N == nullptr)
            return;
        if (S != nullptr)
            N.Chat = S.Chat;            // lines that still have to go out
        S = N;
        S.Version = CR_SAVE_VERSION;
        S.bActive = true;
        S.bManual = false;
        S.bShuffled = bShuffled;
        S.Timing = TimingSel;
        S.Mode = ModeSel;
        S.Pool = Pool;
        if (Pool == 0)
            S.Order = CrMainMaps();
        else
            S.Order = CrBSideMaps();
        if (bShuffled)
            S.Order = ShuffledMaps(S.Order);
        for (int i = 0; i < S.Order.Num(); i++)
            S.MapDone.Add(0);
        S.Map = -1;
        Runners.Empty();
        bSwitchWait = false;
        bPendingStart = false;
        FinBaseMap = -2;
        NextChat = 0;               // the start line goes out with the countdown
        int At = FindMapInOrder(Level);
        FString StartWhere = At == 0 ? " on map 1" : " travel to map 1";
        CrLog("START " + CategoryName(Pool, bShuffled) + " at " + Level + StartWhere);
        // everyone in the lobby now is in the run: map 1 waits for them too
        AVholumeLevelGameState GsR = GetGs();
        if (GsR != nullptr)
        {
            for (int i = 0; i < GsR.PlayerSyncDatas.Num(); i++)
                EnsureRow(GsR.PlayerSyncDatas[i].PlayerIdentity.PlayerId, GsR.PlayerSyncDatas[i].PlayerIdentity.PlayerName);
        }
        if (S.Mode == 2)
        {
            TmBegin(GsR);
        }
        S.PendingLine = StartLine();
        if (At == 0)
        {
            S.Map = 0;
            S.CurMap = S.Order[0];
            MapEnteredAt = Gameplay::GetRealTimeSeconds();
            SaveSession();
            BeginHold();            // freeze + restart + countdown, unfreeze at GO
            AutoTeamBoard();        // SHARED: the one team board at the start of the map
            ProbeNote("run started on map 1");
            return;
        }
        SaveSession();
        ProbeNote("run started, travelling to map 1");
        LoadMap(0);
    }

    // MANUAL: no map control, just listen and time.
    void StartManual()
    {
        if (ModeSel == 2 && !TmReady())
            return;
        if (S != nullptr && S.bActive)
            FinishRun("replaced");      // never lose the standings of the run being replaced
        ReleaseHold(GetGs(), "new run");
        UCrSession N = Cast<UCrSession>(Gameplay::CreateSaveGameObject(TSubclassOf<USaveGame>(UCrSession::StaticClass())));
        if (N == nullptr)
            return;
        if (S != nullptr)
            N.Chat = S.Chat;            // lines that still have to go out
        S = N;
        S.Version = CR_SAVE_VERSION;
        S.bActive = true;
        S.bManual = true;
        S.Timing = TimingSel;
        S.Mode = ModeSel;
        S.Map = -1;
        Runners.Empty();
        bSwitchWait = false;
        bPendingStart = false;
        FinBaseMap = -2;
        if (S.Mode == 2)
        {
            AVholumeLevelGameState GsM = GetGs();
            for (int i = 0; GsM != nullptr && i < GsM.PlayerSyncDatas.Num(); i++)
                EnsureRow(GsM.PlayerSyncDatas[i].PlayerIdentity.PlayerId, GsM.PlayerSyncDatas[i].PlayerIdentity.PlayerName);
            TmBegin(GsM);
        }
        QueueChat(StartLine());
        NextChat = 0;
        CrLog("START manual at " + Level);
        RestartEveryone();
        EnterManualMap(-1, Gameplay::GetRealTimeSeconds());
        SaveSession();
        ProbeNote("manual tracking started");
    }

    void StopRun()
    {
        if (S != nullptr && S.bActive)
            FinishRun("stopped");
    }

    void FinishRun(FString Reason)
    {
        if (S == nullptr || !S.bActive)
            return;
        AVholumeLevelGameState Gs = GetGs();
        ReleaseHold(Gs, "run end");          // never leave anyone frozen
        RestoreBoxes(Gs, "run end");
        // SHARED: the map the run stops on is counted too: bank each attempt into the partials
        // (still active, so the live attempts are read) so the final total and the board row show it.
        if (S.Mode == 1 && S.Map >= 0 && S.Map < S.Order.Num() && !MapDoneAt(S.Map))
            LeaveMap(S.Map);
        for (int row = 0; S.Timing == 0 && row < S.Banked.Num(); row++)
        {
            int L = LiveAttemptOf(row);
            if (L > 0)
                S.Banked[row] = S.Banked[row] + L;
        }
        S.bActive = false;
        bSwitchWait = false;
        bPendingStart = false;
        S.PendingLine = "";
        QueueFinal(Reason);
        SaveLastRun(Reason);
        SaveSession();
        CrLog("STOP " + Reason + " map " + CrI(S.Map + 1));
        SaveLog();
        ProbeNote("run finished " + Reason);
        // spec B: the final board pops open on the host, like the game's own results screen.
        bBoardAuto = false;
        if (!bBoardOpen)
        {
            bBoardOpen = true;
            DrawBoard();
            NextBoard = Gameplay::GetRealTimeSeconds() + 0.2;
            CrLog("BOARD opened at run end");
        }
        bStopArmed = false;
        RunEndedAt = Gameplay::GetRealTimeSeconds();
        if (bMenuOpen)
            RefreshMenu();              // STOP RUN is START RUN again
    }

    // ---- chat ----------------------------------------------------------------------------------
    // Chat from the host, one message per line of the text.
    void QueueChat(FString Text)
    {
        if (Text.Len() == 0 || S == nullptr)
            return;
        TArray<FString> Lines;
        Text.ParseIntoArray(Lines, "\n", true);
        for (int i = 0; i < Lines.Num(); i++)
        {
            ChatQ.Add(Lines[i]);
            S.Chat.Add(Lines[i]);
        }
        while (ChatQ.Num() > 16)
        {
            ChatQ.RemoveAt(0);
            if (S.Chat.Num() > 0)
                S.Chat.RemoveAt(0);
        }
        SaveSession();
    }

    // Something only the host has to know: in the menu when that is open, else in chat.
    void TellHost(FString Text, FString Short)
    {
        if (!bMenuOpen)
        {
            QueueChat(CrSay(Text, Short));
            return;
        }
        MenuNote = Text;
        MenuNoteAt = Gameplay::GetRealTimeSeconds() + 5.0;
        RefreshMenu();
    }

    void FlushChat(AVholumeLevelGameState Gs, float64 Now)
    {
        if (ChatQ.Num() == 0 || Now < NextChat)
            return;
        ANewParkourCharacter Me = Cast<ANewParkourCharacter>(Gameplay::GetPlayerCharacter(0));
        if (Me == nullptr)
            return;                 // still loading: the line waits
        FString Line = ChatQ[0];
        ChatQ.RemoveAt(0);
        if (S != nullptr && S.Chat.Num() > 0)
        {
            S.Chat.RemoveAt(0);
            SaveSession();
        }
        NextChat = Now + CR_POP;
        TArray<FString> Two;
        Line.ParseIntoArray(Two, "\t", true);
        if (Two.Num() == 0)
            return;
        Line = Two[0];
        Sent.Add(Line);             // ChatTick must not read it as a pick or a command
        while (Sent.Num() > 16)
            Sent.RemoveAt(0);
        // The game signs a chat line with the name in the player box. During the countdown that box shows a total,
        // so the real name goes in for the moment of sending.
        int Mine = -1;
        for (int i = 0; i < Gs.PlayerSyncDatas.Num() && bBoxOverride; i++)
        {
            if (Gs.PlayerSyncDatas[i].PlayerIdentity.PlayerId == Gs.GetHostPlayerId())
                Mine = i;
        }
        int Row = Mine < 0 ? -1 : SaveRow(Gs.PlayerSyncDatas[Mine].PlayerIdentity.PlayerId);
        FString Box = "";
        if (Row >= 0 && Row < S.Names.Num() && S.Names[Row].Len() > 0)
        {
            Box = Gs.PlayerSyncDatas[Mine].PlayerIdentity.PlayerName;
            Gs.PlayerSyncDatas[Mine].PlayerIdentity.PlayerName = S.Names[Row];
        }
        Me.SendChatMessage(Line, EChatMessageType::Player, Two.Num() > 1 ? Two[1] : Line);
        if (Box.Len() > 0)
            Gs.PlayerSyncDatas[Mine].PlayerIdentity.PlayerName = Box;
    }

    // The game's chat log: /startrun, /startrandomrun (both with an optional "bside") and /stoprun.
    void ChatTick(AVholumeLevelGameState Gs)
    {
        int Num = Gs.ChatHistory.Num();
        if (ChatSeen < 0 || ChatSeen > Num)
        {
            ChatSeen = Num;     // only messages from now on (also after a /clear)
            return;
        }
        for (int i = ChatSeen; i < Num; i++)
        {
            FChatMessage C = Gs.ChatHistory[i];
            if (C.Type != EChatMessageType::Player)
                continue;
            if (Gs.IsLocalMulticastTarget(C.PlayerId) && Sent.Contains(C.Message))
                continue;           // our own line
            FString L = C.Message.TrimStartAndEnd().ToLower();
            TArray<FString> P;
            L.ParseIntoArray(P, " ", true);
            if (P.Num() == 0)
                continue;
            if (ModeSel == 2)
            {
                int Pick = TmWord(P);
                if (Pick > 0)
                {
                    TmChatPick(Gs, C.PlayerId, Pick);
                    continue;
                }
            }
            FString Cmd = P[0];
            bool bB = false;
            for (int a = 1; a < P.Num(); a++)
            {
                if (P[a] == "bside" || P[a] == "b-side" || P[a] == "beside" || P[a] == "b")
                    bB = true;
            }
            if (Cmd == "/startrandomrun" || Cmd == "/startrun")
            {
                if (!Gs.IsLocalMulticastTarget(C.PlayerId))
                    continue;           // host only, like /stoprun
                StartRun(bB ? 1 : 0, Cmd == "/startrandomrun");
            }
            else if (Cmd == "/stoprun")
            {
                if (Gs.IsLocalMulticastTarget(C.PlayerId))
                    StopRun();
            }
        }
        ChatSeen = Num;
    }

    // Standings line for a map that just ended: placements by level time, then total time.
    FString BuildMapLine(int M)
    {
        if (S == nullptr || M < 0 || M >= S.Order.Num())
            return "";
        if (S.Mode == 1)
            return BuildTeamLine(M);
        if (S.Mode == 2)
            return TmMapLine(M);
        TArray<int> Ord;
        for (int p = 0; p < S.Ids.Num(); p++)
        {
            int Sp = SplitOf(p, M);
            if (Sp <= 0)
                continue;
            int At = Ord.Num();
            for (int o = 0; o < Ord.Num(); o++)
            {
                if (Sp < SplitOf(Ord[o], M))
                {
                    At = o;
                    break;
                }
            }
            Ord.Insert(p, At);
        }
        TArray<FString> Parts;
        int Show = Ord.Num() > 4 ? 3 : Ord.Num();      // a full lobby: the top 3, chat stays short (the board has everyone)
        for (int i = 0; i < Show; i++)
            Parts.Add(CrI(i + 1) + ". " + CrEll(S.Names[Ord[i]], 14) + " " + CrSplit(SplitOf(Ord[i], M)));
        FString Out = Ord.Num() > 0 ? CrWrap(MapHead(M), Parts) : NoFinish(M);
        if (Ord.Num() > 0)
            Out = CrSay(Out, CrEll(ShortAt(M), 11) + ": " + CrEll(S.Names[Ord[0]], 10) + " " + CrSplit(SplitOf(Ord[0], M)));
        if (M == 0)
            return Out;             // the totals are the same times
        TArray<FString> Top;
        TArray<int> All = OrderedRows();
        FString Lead = "";
        for (int i = 0; i < All.Num() && Top.Num() < 3; i++)
        {
            if (!IsDnf(All[i]) && !IsLate(All[i]) && TotalOf(All[i]) > 0)
            {
                if (Top.Num() == 0)
                    Lead = "Leading: " + CrEll(S.Names[All[i]], 12) + " " + CrSplit(TotalOf(All[i]));
                Top.Add(CrI(Top.Num() + 1) + ". " + CrEll(S.Names[All[i]], 14) + " " + CrSplit(TotalOf(All[i])) + (MissedBy(All[i]) > 0 ? ", missed " + CrI(MissedBy(All[i])) : ""));
            }
        }
        return Top.Num() > 0 ? Out + "\n" + CrSay(CrWrap("Overall", Top), Lead) : Out;
    }

    FString NoFinish(int M) { return CrSay(MapHead(M) + " | nobody finished", CrEll(ShortAt(M), 16) + ": no finish"); }

    FString MapHead(int M)
    {
        FString N = "Map " + CrI(M + 1);
        if (!S.bManual)
            N += " of " + CrI(S.Order.Num());
        return N + ", " + CrShort(S.Order[M]);
    }

    // SHARED chat line: one team line per map, no placements (spec MODE VS / SHARED).
    FString BuildTeamLine(int M)
    {
        if (S == nullptr || M < 0 || M >= S.Order.Num())
            return "";
        if (TeamMapTime(M) <= 0)
            return NoFinish(M);
        int Tot = TeamTotal();
        if (!MapDoneAt(M))
            Tot += TeamMapTime(M);      // the map is being left without being closed
        return CrSay(MapHead(M) + " | " + CrSplit(TeamMapTime(M)) + (M > 0 ? " | total " + CrSplit(Tot) : ""), CrEll(ShortAt(M), 18) + ": " + CrSplit(TeamMapTime(M)));
    }

    // Maps the run has been through that this player has no time on. The map being played does not count yet.
    int MissedBy(int Row)
    {
        int N = 0;
        for (int m = 0; S != nullptr && m < S.Order.Num(); m++)
        {
            if (HasSplit(Row, m))
                continue;
            bool bCounts = MapDoneAt(m);
            for (int p = 0; p < S.Ids.Num() && !bCounts && m != S.Map; p++)
                bCounts = HasSplit(p, m);
            if (bCounts)
                N++;
        }
        return N;
    }

    // Lowest total first; DNF last, LATE behind everyone who was in from the start. Whoever missed a map is behind
    // everybody who missed fewer: a total without it is not comparable.
    TArray<int> OrderedRows()
    {
        TArray<int> Ord;
        if (S == nullptr)
            return Ord;
        TArray<int> Rank;
        TArray<int> Key;
        for (int p = 0; p < S.Ids.Num(); p++)
        {
            Rank.Add((IsDnf(p) ? 2000 : (IsLate(p) ? 1000 : 0)) + MissedBy(p));
            Key.Add(TotalOf(p));
            int At = Ord.Num();
            for (int o = 0; o < Ord.Num(); o++)
            {
                int q = Ord[o];
                if (Rank[p] < Rank[q] || (Rank[p] == Rank[q] && Key[p] < Key[q]))
                {
                    At = o;
                    break;
                }
            }
            Ord.Insert(p, At);
        }
        return Ord;
    }

    FString FinalHead(FString Reason) { return Reason == "complete" ? "Run complete" : "Run stopped"; }

    void QueueFinal(FString Reason)
    {
        if (S != nullptr && S.Mode == 1)
        {
            QueueFinalTeam(Reason);
            return;
        }
        if (S != nullptr && S.Mode == 2)
        {
            TmFinal(Reason);
            return;
        }
        TArray<int> Ord = OrderedRows();
        int Win = -1;
        for (int i = 0; i < Ord.Num(); i++)
        {
            if (!IsDnf(Ord[i]) && !IsLate(Ord[i]))
            {
                Win = Ord[i];
                break;
            }
        }
        FString Hdr = FinalHead(Reason);
        if (Win >= 0)
            Hdr += (Reason == "complete" ? ". Winner: " : ". In front: ") + S.Names[Win] + " " + CrTime(TotalOf(Win));
        FString Short = Win >= 0 ? (Reason == "complete" ? "Winner: " : "In front: ") + CrEll(S.Names[Win], 12) + " " + CrSplit(TotalOf(Win)) : FinalHead(Reason);
        QueueChat(CrSay(Hdr, Short));
        if (!SettingsPage.CrChatStandings())
            return;             // chat standings off: only the header/winner line
        TArray<FString> Parts;
        for (int i = 0; i < Ord.Num() && i < CR_PLAYERS; i++)
        {
            int p = Ord[i];
            FString Line = CrI(i + 1) + ". " + CrEll(S.Names[p], 14) + " " + CrTime(TotalOf(p));
            if (IsDnf(p))
                Line += " DNF";
            else if (IsLate(p))
                Line += " joined late";
            else if (MissedBy(p) > 0)
                Line += ", missed " + CrI(MissedBy(p));
            Parts.Add(Line);
        }
        if (Ord.Num() > CR_PLAYERS)
            Parts.Add("+" + CrI(Ord.Num() - CR_PLAYERS) + " more");
        QueueChat(CrSay(CrWrap("", Parts), Short));
    }

    // SHARED final: the team total and the best / slowest map, no winner or ranking words.
    void QueueFinalTeam(FString Reason)
    {
        if (S == nullptr)
            return;
        FString Hdr = FinalHead(Reason);
        FString Short = "Total time " + CrTime(TeamTotalShown());
        QueueChat(CrSay(Hdr + ". " + Short, Short));
        if (!SettingsPage.CrChatStandings())
            return;
        int Best = -1;
        int Worst = -1;
        for (int m = 0; m < S.Order.Num(); m++)
        {
            if (!MapDoneAt(m))
                continue;
            int T = TeamMapTime(m);
            if (T <= 0)
                continue;
            if (Best < 0 || T < TeamMapTime(Best))
                Best = m;
            if (Worst < 0 || T > TeamMapTime(Worst))
                Worst = m;
        }
        if (Best < 0)
            return;
        FString Line = "Best map " + CrShort(S.Order[Best]) + " " + CrSplit(TeamMapTime(Best));
        if (Worst != Best)
            Line += " | Slowest map " + CrShort(S.Order[Worst]) + " " + CrSplit(TeamMapTime(Worst));
        QueueChat(CrSay(Line, Short));
    }

    // ---- last run JSON (for the hub) ------------------------------------------------------------
    void SaveLastRun(FString Reason)
    {
        UCrLast L = Cast<UCrLast>(Gameplay::CreateSaveGameObject(TSubclassOf<USaveGame>(UCrLast::StaticClass())));
        if (L == nullptr)
            return;
        FString J = "{\"v\":2,\"mod\":\"CoopRun\",\"version\":\"" + CR_VERSION + "\"";
        FString At = FDateTime::UtcNow().ToString();
        J += ",\"at\":\"" + At + "\"";
        J += ",\"reason\":\"" + Reason + "\"";
        J += S.bManual ? ",\"mode\":\"manual\"" : ",\"mode\":\"auto\"";
        FString PoolName = S.Pool == 0 ? "main" : "bside";
        J += ",\"pool\":\"" + PoolName + "\"";
        J += S.bShuffled ? ",\"shuffled\":true" : ",\"shuffled\":false";
        if (S.Mode == 2)
        {
            J += ",\"team_time\":\"" + (SettingsPage.CrSharedSum() ? "sum" : "longest") + "\",\"teams\":[";
            TArray<int> Ot = TmOrder();
            for (int t = 0; t < Ot.Num(); t++)
                J += (t > 0 ? "," : "") + "{\"team\":" + CrI(Ot[t]) + ",\"total_ms\":" + CrI(TmTotal(Ot[t])) + ",\"filled\":" + (TmTotalEst(Ot[t]) ? "true" : "false") + "}";
            J += "]";
        }
        J += ",\"maps\":[";
        for (int m = 0; m < S.Order.Num(); m++)
        {
            if (m > 0)
                J += ",";
            J += "\"" + CrShort(S.Order[m]) + "\"";
        }
        J += "],\"players\":[";
        for (int p = 0; p < S.Ids.Num(); p++)
        {
            if (p > 0)
                J += ",";
            FString Nm = S.Names[p].Replace("\"", "'").Replace("\\", "/");
            J += "{\"name\":\"" + Nm + "\"";
            int T = TotalOf(p);
            FString Ts = f"{T}";
            J += ",\"total_ms\":" + Ts;
            if (S.Mode == 2)
                J += ",\"team\":" + CrI(TmOf(p)) + ",\"team_from\":" + CrI(S.TeamFrom[p] + 1);
            J += IsDnf(p) ? ",\"dnf\":true" : ",\"dnf\":false";
            J += IsLate(p) ? ",\"late\":true" : ",\"late\":false";
            J += ",\"splits_ms\":[";
            int Done = 0;
            for (int m = 0; m < S.Order.Num(); m++)
            {
                if (m > 0)
                    J += ",";
                int Sp = SplitOf(p, m);
                if (Sp > 0)
                    Done++;
                int V = Sp > 0 ? Sp : -1;
                FString Vs = f"{V}";
                J += Vs;
            }
            J += "]";
            FString Ds = f"{Done}";
            J += ",\"maps_done\":" + Ds;
            J += "}";
        }
        J += "]}";
        L.Json = J;
        for (int i = 0; i < ChatQ.Num(); i++)
        {
            TArray<FString> Two;
            ChatQ[i].ParseIntoArray(Two, "\t", true);
            if (Two.Num() > 0)
                L.Lines.Add(Two[0]);
        }
        Gameplay::SaveGameToSlot(L, "CoopRunLastRun", 0);
    }

    // ---- probe (F4): raw per-player numbers, for checkpoint vs full restart testing -------------
    UCrProbe LoadProbe()
    {
        UCrProbe P = Cast<UCrProbe>(Gameplay::LoadGameFromSlot("CoopRunProbe", 0));
        if (P == nullptr)
            P = Cast<UCrProbe>(Gameplay::CreateSaveGameObject(TSubclassOf<USaveGame>(UCrProbe::StaticClass())));
        return P;
    }

    void SaveProbe()
    {
        if (!bProbeDirty)
            return;
        UCrProbe P = LoadProbe();
        if (P == nullptr)
            return;
        for (int i = 0; i < ProbeQ.Num(); i++)
            P.Lines.Add(ProbeQ[i]);
        ProbeQ.Empty();
        while (P.Lines.Num() > CR_PROBE_MAX)
            P.Lines.RemoveAt(0);
        Gameplay::SaveGameToSlot(P, "CoopRunProbe", 0);
        bProbeDirty = false;
    }

    void ProbeLine(FString L)
    {
        if (!bProbe)
            return;
        float64 T = Gameplay::GetRealTimeSeconds();
        FString Lv = Level;
        FString Wall = FDateTime::Now().ToString();
        FString Ts = CrNum(T);
        FString Full = "[" + Wall + "] [" + Ts + "] " + Lv + " " + L;
        Print(Full);
        ProbeQ.Add(Full);
        bProbeDirty = true;
    }

    void ProbeNote(FString L)
    {
        ProbeLine(L);
    }

    void ToggleProbe()
    {
        bProbe = !bProbe;
        ProbeNote(bProbe ? "probe ON" : "probe OFF");
        if (!bProbe)
            SaveProbe();
        RefreshMenu();
    }

    // ---- always-on log: last 300 lines to the Output Log and the "CoopRunEvents" save slot ----------
    void CrLog(FString L)
    {
        FString Wall = FDateTime::Now().ToString();
        FString Full = "[" + Wall + "] " + L;
        Print(Full);
        LogQ.Add(Full);
        while (LogQ.Num() > 800)
            LogQ.RemoveAt(0);
        bLogDirty = true;
    }

    void SaveLog()
    {
        if (!bLogDirty)
            return;
        UCrLog G = Cast<UCrLog>(Gameplay::LoadGameFromSlot("CoopRunEvents", 0));
        if (G == nullptr)
            G = Cast<UCrLog>(Gameplay::CreateSaveGameObject(TSubclassOf<USaveGame>(UCrLog::StaticClass())));
        if (G == nullptr)
            return;
        for (int i = 0; i < LogQ.Num(); i++)
            G.Lines.Add(LogQ[i]);
        LogQ.Empty();
        while (G.Lines.Num() > 800)
            G.Lines.RemoveAt(0);
        Gameplay::SaveGameToSlot(G, "CoopRunEvents", 0);
        bLogDirty = false;
    }

    // ---- host menu (F10, keyboard: Up/Down, F8 select) ------------------------------------------
    void ToggleMenu()
    {
        bMenuOpen = !bMenuOpen;
        APlayerController PC = Gameplay::GetPlayerController(0);
        if (PC == nullptr)
            return;
        FVector2D VS = WidgetLayout::GetViewportSize();
        if (Menu != nullptr && (Math::Abs(VS.X - MenuView.X) >= 1.0 || Math::Abs(VS.Y - MenuView.Y) >= 1.0))
        {
            Menu.RemoveFromParent();    // the window has another size: place the menu again
            Menu = nullptr;
            if (TeamsPage != nullptr)
                TeamsPage.RemoveFromParent();
            TeamsPage = nullptr;
            TpLabel.Empty();
            TpValue.Empty();
            SettingsPage.CrPlace();
        }
        bStopArmed = false;
        SettingsPage.CrEnsure(PC);      // builds the page once (needs a player controller)
        if (Menu == nullptr)
            BuildMenu(PC);
        if (Menu == nullptr)
            return;
        Menu.SetVisibility(bMenuOpen ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
        if (bMenuOpen)
            RefreshMenu();
        else
            SettingsPage.CrClose();     // the pages never outlive the menu
        if (!bMenuOpen)
            TpClose();
    }

    // Vertical spot of one selectable menu row (0-based). The gaps hold the section separators;
    // 4 sections (spec MENU ORDER): mode + timer / the four run types / tracking / settings.
    float MenuRowTop(int Sel)
    {
        if (Sel < 4)
            return float(56 + Sel * 26);             // MODE, TEAM TIME, TEAMS, TIMER
        if (Sel < 6)
            return float(170 + (Sel - 4) * 26);      // MAPS, START RUN
        return float(232);                          // SETTINGS
    }

    // Rows that mean nothing in the chosen mode are grey and skipped.
    bool MenuRowOn(int Sel)
    {
        if (Sel == 1)
            return ModeSel != 0;
        if (Sel == 2)
            return ModeSel == 2;
        return true;
    }

    FString ModeName(int M) { return M == 0 ? "Versus" : (M == 1 ? "Shared" : "Teams"); }

    // What the MAPS row can be: 0 main, 1 B-sides, 2 main shuffled, 3 B-sides shuffled, 4 the host loads the maps.
    int MapsSel = 0;

    FString MapsName(int M)
    {
        if (M == 4)
            return "I pick each map";
        return CategoryName(M % 2, M >= 2);
    }

    // One plain sentence about the selected row.
    FString MenuHint(int Sel)
    {
        bool bOn = S != nullptr && S.bActive;
        if (bOn && (Sel == 0 || Sel == 3 || Sel == 4 || (Sel == 1 && S.Mode == 2)))
            return "Can be changed after this run.";
        if (Sel == 0)
        {
            if (ModeSel == 0)
                return "Everyone for themselves. Lowest total time wins.";
            if (ModeSel == 1)
                return "Everyone is one team with one total time.";
            return "Teams race each other. Lowest team total wins.";
        }
        if (Sel == 1)
            return SettingsPage.CrSharedSum() ? "Each map counts everyone's time added together." : "Each map counts the slowest player's time.";
        if (Sel == 2)
            return bOn ? "Put a player who joined late in a team." : "How many teams, how big, who is in which.";
        if (Sel == 3)
            return TimingSel == 0 ? "The clock runs on: restarts cost you time." : "Only your finish time counts, restarts are free.";
        if (Sel == 4)
            return MapsSel == 4 ? "You load the maps, the mod keeps the times." : "The next map loads when everyone has finished.";
        if (Sel == 5)
        {
            if (bOn)
                return bStopArmed ? "Press F8 again to stop the run." : "Ends the run and shows the result.";
            return MapsSel == 4 ? "Starts keeping times on the map you are on." : "Takes everyone to map 1, then counts down.";
        }
        return "Countdown, lobby size, chat, board and keys.";
    }

    void BuildMenu(APlayerController PC)
    {
        FVector2D VS = WidgetLayout::GetViewportSize();
        float64 Sc = WidgetLayout::GetViewportScale();
        if (Sc <= 0.01)
            Sc = 1.0;
        float64 W = 640.0;
        float64 H = 316.0;
        Menu = Cast<UCrPanel>(WidgetBlueprint::CreateWidget(TSubclassOf<UUserWidget>(UCrPanel::StaticClass()), PC));
        if (Menu == nullptr)
            return;
        MenuView = VS;
        Menu.bGameFont = true;
        MLabel.Empty();
        MValue.Empty();
        Menu.Build(float((VS.X / Sc - W) * 0.5), float((VS.Y / Sc - H) * 0.5), float(W), float(H), 0, 16, 12, 26.0);
        Menu.SetLine(Menu.Title, "COOP RUN", CrGold());
        MStatus = Menu.AddText("", 10, CrGrey(), 16, 32);
        // Fixed columns: labels left at 16, values in their own column (never overlapping).
        for (int r = 0; r < CR_MENU_ROWS; r++)
        {
            float YR = MenuRowTop(r);
            MLabel.Add(Menu.AddText("", 11, CrWhite(), 16, YR));
            MValue.Add(Menu.AddText("", 11, CrGrey(), 240, YR));
        }
        // thin lines between the three sections: how you play / the run / settings
        Menu.AddRect(FLinearColor(1, 1, 1, 0.10), 16, 162, float(W) - 32, 1);
        Menu.AddRect(FLinearColor(1, 1, 1, 0.10), 16, 224, float(W) - 32, 1);
        Menu.AddRect(FLinearColor(1, 1, 1, 0.10), 16, 260, float(W) - 32, 1);
        MHint = Menu.AddText("", 10, CrWhite(), 16, 269);
        MHover = Menu.AddRect(FLinearColor(0.45, 0.80, 0.85, 0.14), 8, 50, float(W) - 16, 24);
        MHover.SetVisibility(ESlateVisibility::Collapsed);
        Menu.AddToViewport(70);
        Menu.SetVisibility(ESlateVisibility::Collapsed);
    }

    FString MenuState()
    {
        if (S == nullptr || S.Order.Num() == 0)
            return "No run yet";
        int N = S.Order.Num();
        int At = S.Map + 1;
        FString Out = (S.bActive ? "Running: " : "Last run: ") + ModeName(S.Mode) + ", ";
        if (S.bManual)
            return Out + f"map {At}";
        Out += CategoryName(S.Pool, S.bShuffled);
        return At > 0 ? Out + f", map {At} of {N}" : Out;
    }

    void MenuRow(int R, FString Label, FString Value, FLinearColor VC)
    {
        bool bUse = MenuRowOn(R);
        Menu.SetLine(MLabel[R], Label, !bUse ? CrDim() : (R == MenuSel ? CrAccent() : CrWhite()));
        Menu.SetLine(MValue[R], bUse ? Value : "-", bUse ? VC : CrDim());
    }

    void RefreshMenu()
    {
        if (Menu == nullptr)
            return;
        bool bOn = S != nullptr && S.bActive;
        while (!MenuRowOn(MenuSel))
            MenuSel--;
        Menu.SetLine(MStatus, MenuState(), bOn ? CrAccent() : CrGrey());
        FLinearColor VC = bOn ? CrGrey() : CrGold();        // grey = fixed until the run is over
        MenuRow(0, "MODE", ModeName(ModeSel), VC);
        MenuRow(1, "TEAM TIME", SettingsPage.CrSharedSum() ? "Added together" : "Slowest player", bOn && S.Mode == 2 ? CrGrey() : CrGold());
        MenuRow(2, "TEAMS", TmMenuText(), CrGold());
        MenuRow(3, "TIMER", TimingSel == 0 ? "Speedrun" : "Level times", VC);
        MenuRow(4, "MAPS", MapsName(bOn ? RunMaps() : MapsSel), VC);
        MenuRow(5, bOn ? "STOP RUN" : "START RUN", "", CrGrey());
        MenuRow(6, "SETTINGS", "", CrGrey());
        Menu.SetLine(MHint, MenuNote != "" ? MenuNote : MenuHint(MenuSel), MenuNote != "" ? CrGold() : CrWhite());
        Menu.SetLine(Menu.Footer, SettingsPage.CrMenuFooter(), CrGrey());
        if (MHover != nullptr)
        {
            Cast<UCanvasPanelSlot>(MHover.Slot).SetPosition(FVector2D(8, MenuRowTop(MenuSel) - 4));
            MHover.SetVisibility(ESlateVisibility::HitTestInvisible);
        }
    }

    int RunMaps()
    {
        if (S == nullptr || S.Order.Num() == 0)
            return MapsSel;
        return S.bManual ? 4 : S.Pool + (S.bShuffled ? 2 : 0);
    }

    UFUNCTION()
    void MenuPoll()
    {
        if (!bMenuOpen || Menu == nullptr)
            return;
        APlayerController PC = Gameplay::GetPlayerController(0);
        if (PC == nullptr)
            return;
        // a page takes the place of the menu, it does not lie on top of it
        Menu.SetVisibility(bTeamsOpen || SettingsPage.CrIsOpen() ? ESlateVisibility::Collapsed : ESlateVisibility::HitTestInvisible);
        if (bTeamsOpen)
        {
            TpPoll(PC);
            return;
        }
        if (SettingsPage.CrIsOpen())
        {
            // reuses the menu's own edge states: no double trigger when the page closes
            if (SettingsPage.CrPoll(PC, bKeyUp, bKeyDown, bKeyF8))
                RefreshMenu();
            return;
        }
        // separators are never rows: Up/Down only walk the CR_MENU_ROWS selectable rows
        if (KeyEdge(PC, EKeys::Down, bKeyDown))
        {
            bStopArmed = false;
            do
            {
                MenuSel = MenuSel + 1 >= CR_MENU_ROWS ? 0 : MenuSel + 1;
            } while (!MenuRowOn(MenuSel));
            RefreshMenu();
        }
        if (KeyEdge(PC, EKeys::Up, bKeyUp))
        {
            bStopArmed = false;
            do
            {
                MenuSel = MenuSel <= 0 ? CR_MENU_ROWS - 1 : MenuSel - 1;
            } while (!MenuRowOn(MenuSel));
            RefreshMenu();
        }
        if (MenuNote != "" && Gameplay::GetRealTimeSeconds() > MenuNoteAt)
        {
            MenuNote = "";
            RefreshMenu();
        }
        if (bStopArmed && Gameplay::GetRealTimeSeconds() > StopArmedAt + 4.0)
        {
            bStopArmed = false;
            RefreshMenu();
        }
        if (KeyEdge(PC, EKeys::F8, bKeyF8))
            MenuAction(MenuSel);
    }

    void MenuAction(int Row)
    {
        bool bOn = S != nullptr && S.bActive;
        if (Row == 0)
            ToggleMode();
        else if (Row == 1)
        {
            if (!bOn || S.Mode != 2)
                SettingsPage.CrToggleSum();
            TmRev++;
        }
        else if (Row == 2)
            TpOpen();
        else if (Row == 3)
            ToggleTimer();
        else if (Row == 4 && !bOn)
        {
            MapsSel = MapsSel >= 4 ? 0 : MapsSel + 1;
            SaveMenuPicks();
        }
        else if (Row == 5 && bOn)
        {
            // twice, so that a second press on START RUN never ends the run
            if (!bStopArmed)
            {
                bStopArmed = true;
                StopArmedAt = Gameplay::GetRealTimeSeconds();
            }
            else
            {
                bStopArmed = false;
                StopRun();
            }
        }
        else if (Row == 5 && Gameplay::GetRealTimeSeconds() > RunEndedAt + 2.0)
        {
            if (MapsSel == 4)
                StartManual();
            else
                StartRun(MapsSel % 2, MapsSel >= 2);
            if (S != nullptr && S.bActive && bMenuOpen)
            {
                ToggleMenu();           // out of the way for the run
                return;
            }
        }
        else if (Row == 6)
            SettingsPage.CrOpen();
        RefreshMenu();
    }

    // Timer mode (spec: TIMER row): SPEEDRUN or LEVEL TIMES, locked while a run is active.
    void ToggleTimer()
    {
        if (S != nullptr && S.bActive)
        {
            CrLog("MENU timer locked: run active");
            return;
        }
        TimingSel = TimingSel == 0 ? 1 : 0;
        SaveMenuPicks();
        CrLog("MENU timer " + (TimingSel == 0 ? "SPEEDRUN" : "LEVEL TIMES"));
    }

    // Race mode (spec: MODE toggle VS / SHARED): VS = everyone races, SHARED = one team.
    // Locked while a run is active, saved in the session like the timing mode.
    void ToggleMode()
    {
        if (S != nullptr && S.bActive)
        {
            CrLog("MENU mode locked: run active");
            return;
        }
        ModeSel = ModeSel >= 2 ? 0 : ModeSel + 1;
        SaveMenuPicks();
        CrLog("MENU mode " + (ModeSel == 0 ? "VS" : (ModeSel == 1 ? "SHARED" : "TEAMS")));
    }

    // ---- leaderboard (F9): one small panel per player, 2 rows of 4 ------------------------------
    void ToggleBoard()
    {
        bBoardAuto = false;         // the key takes over: an auto board is not closed by us any more
        bBoardOpen = !bBoardOpen;
        if (bBoardOpen)
            DrawBoard();
        else
            HideBoard();
    }

    void HideBoard()
    {
        for (int i = 0; i < BoardPanels.Num(); i++)
        {
            if (BoardPanels[i] != nullptr)
                BoardPanels[i].SetVisibility(ESlateVisibility::Collapsed);
        }
        if (TeamBar != nullptr)
            TeamBar.SetVisibility(ESlateVisibility::Collapsed);
    }

    // Which board: 0 VERSUS panels, 1 SHARED table, 2 one list of players (VERSUS from 5, SHARED from 9).
    // The run's map names, worked out once: the boards ask for them five times a second.
    TArray<FString> NameKeys;
    TArray<FString> NameVals;

    FString ShortAt(int M)
    {
        while (NameKeys.Num() <= M)
        {
            NameKeys.Add("");
            NameVals.Add("");
        }
        if (NameKeys[M] != S.Order[M])
        {
            NameKeys[M] = S.Order[M];
            NameVals[M] = CrShort(S.Order[M]);
        }
        return NameVals[M];
    }

    int PanelMaps = 0;              // map rows in each VERSUS panel

    int BoardKind()
    {
        if (S == nullptr)
            return 0;
        if (S.Mode == 2)
            return 3;
        if (S.Ids.Num() > (S.Mode == 1 ? CR_PLAYERS : 4))
            return 2;                // a panel per player would cover the whole screen
        return S.Mode == 1 ? 1 : 0;
    }

    void EnsureBoard()
    {
        int ModeNow = BoardKind();
        int NPNow = 0;
        int MapsNow = 0;
        if (ModeNow == 1 && S != nullptr)
        {
            NPNow = S.Ids.Num();
            if (NPNow > CR_PLAYERS)
                NPNow = CR_PLAYERS;
            MapsNow = S.Order.Num();
        }
        if (ModeNow == 0 && S != nullptr)
            MapsNow = Math::Clamp(S.Order.Num(), 1, CR_MAXMAPS);
        if (ModeNow == 2)
        {
            NPNow = S.Ids.Num();
            if (NPNow > CR_BIGMAX)
                NPNow = CR_BIGMAX;
        }
        if (ModeNow == 3)
        {
            NPNow = TmCols().Num() * 100 + TmBoardPlayers();
            MapsNow = S.Order.Num();
        }
        FVector2D VS = WidgetLayout::GetViewportSize();
        bool bView = Math::Abs(VS.X - BoardView.X) < 1.0 && Math::Abs(VS.Y - BoardView.Y) < 1.0;
        bool bSame = bView && BoardPanelSize == SettingsPage.CrBoardSize() && BoardPanelMode == ModeNow;
        // SHARED is one panel whose shape (player columns, map rows) must match the run
        bool bHave = ModeNow != 0 ? (TeamBar != nullptr && TeamBarPlayers == NPNow && TeamBarMaps == MapsNow) : (BoardPanels.Num() > 0 && PanelMaps == MapsNow);
        if (bSame && bHave)
            return;
        HideBoard();                // the mode, the size or the SHARED shape changed: rebuild at the new geometry
        for (int p = 0; p < BoardPanels.Num(); p++)
            BoardPanels[p].RemoveFromParent();
        BoardPanels.Empty();
        BoardView = VS;
        if (TeamBar != nullptr)
        {
            TeamBar.RemoveFromParent();      // the old widget is replaced, not stacked under the new one
            TeamBar = nullptr;
        }
        BoardPanelSize = SettingsPage.CrBoardSize();
        BoardPanelMode = ModeNow;
        bool bCompact = BoardPanelSize == 1;
        APlayerController PC = Gameplay::GetPlayerController(0);
        if (PC == nullptr)
            return;
        float64 Sc = WidgetLayout::GetViewportScale();
        if (Sc <= 0.01)
            Sc = 1.0;
        float64 VW = VS.X / Sc;
        float64 VH = VS.Y / Sc;
        float64 Margin = 12.0;
        float64 Gap = 8.0;
        // SHARED: ONE narrow vertical board on the side (spec SHARED BOARD LAYOUT), no wide top bar
        // and no per-player panels.
        if (ModeNow == 1)
        {
            BuildTeamBoard(PC, VW, VH, Margin, NPNow, MapsNow, bCompact);
            return;
        }
        if (ModeNow == 2)
        {
            BuildBigBoard(PC, VW, VH, Margin, NPNow, bCompact);
            return;
        }
        if (ModeNow == 3)
        {
            BuildTeamsBoard(PC, VW, VH, Margin, NPNow, MapsNow, bCompact);
            return;
        }
        float64 PW = (VW - Margin * 2.0 - Gap * 3.0) / 4.0;
        float64 Top = Margin;
        // Panel height follows its content (rows + footer below the last row, nothing overlapping);
        // the row step shrinks only when a long run would not fit the screen height.
        float64 Step = bCompact ? 10.0 : 13.0;
        float64 MaxPH = VH - Top - Margin;
        if (MaxPH > 160.0)
            Step = Math::Clamp((MaxPH - 56.0) / float64(MapsNow), 9.0, Step);
        float64 PH = 30.0 + float64(MapsNow) * Step + 26.0;
        PanelMaps = MapsNow;
        for (int p = 0; p < 4; p++)
        {
            float64 X = Margin + float64(p) * (PW + Gap);
            float64 Y = Top;
            UCrPanel P = Cast<UCrPanel>(WidgetBlueprint::CreateWidget(TSubclassOf<UUserWidget>(UCrPanel::StaticClass()), PC));
            if (P == nullptr)
                continue;
            P.Build(float(X), float(Y), float(PW), float(PH), MapsNow,
                bCompact ? 12 : 13, bCompact ? 8 : 10, float(Step));
            P.BuildGrid(MapsNow, 1, float(PW * 0.56), float(PW * 0.44 - 6.0), float(Step), bCompact ? 8 : 10, float(PW));
            P.AddToViewport(65);
            P.SetVisibility(ESlateVisibility::Collapsed);
            BoardPanels.Add(P);
        }
    }

    // SHARED: one narrow vertical board on the side. Rows = the run's maps in order (a window of
    // them when the run is long), columns = the team split then one column per player, plus a TOTAL
    // row (team total and every player's own sum). Spec: SHARED BOARD LAYOUT.
    void BuildTeamBoard(APlayerController PC, float64 VW, float64 VH, float64 Margin, int NP, int Maps, bool bCompact)
    {
        if (S == nullptr)
            return;
        bool bMany = NP > 4;                         // tighter columns, so all 8 players fit on the screen
        int RowSize = bCompact ? 9 : 10;
        if (bMany)
            RowSize = RowSize - 1;
        int TitleSize = bCompact ? 10 : 11;
        float64 Step = bCompact ? 14.5 : 16.0;
        // map column: number + short name, capped so one long name cannot blow the panel up
        int LabW = 4;
        for (int m = 0; m < S.Order.Num(); m++)
        {
            int L = CrShort(S.Order[m]).Len() + 3;
            if (L > LabW)
                LabW = L;
        }
        if (LabW > 18)
            LabW = 18;
        LabW = LabW + 1;
        // a window of map rows, never more than fits the screen comfortably
        int Vis = Math::FloorToInt((VH * 0.60 - 56.0) / Step);
        if (Vis < 5)
            Vis = 5;
        if (Vis > 18)
            Vis = 18;
        if (Maps > 0 && Maps < Vis)
            Vis = Maps;
        int NumRows = Vis + 2;                       // header + map window + total
        float64 CharPx = float64(RowSize) * 0.80;
        float64 LabPx = float64(LabW) * CharPx + 8.0;
        // player columns: default 9 characters (fits a time), wider for a long name up to 12, then cut with ...
        int ColW = 9;
        for (int p = 0; p < NP && p < S.Names.Num(); p++)
        {
            if (S.Names[p].Len() > ColW)
                ColW = S.Names[p].Len();
        }
        if (ColW > 10)
            ColW = 10;
        if (bMany)
            ColW = 8;                                // totals in tenths here ("223:29.9"), names cut to match
        TeamBarColW = ColW;
        float64 ColPx = float64(ColW) * CharPx + 16.0;
        float64 W = 34.0 + LabPx + ColPx * float64(NP + 1);
        if (W < 240.0)
            W = 240.0;
        // the title (team, timer, map n/N) must fit too
        int TitleChars = 11 + (S.Timing == 1 ? 19 : 0) + (S.bActive ? 12 : 0);
        float64 WT = 24.0 + float64(TitleChars) * float64(TitleSize) * 0.62;
        if (W < WT)
            W = WT;
        // too wide for this screen: narrower columns, never columns past the edge
        float64 MaxW = VW * (bMany ? 0.62 : 0.46);
        if (W > MaxW)
        {
            W = MaxW;
            ColPx = Math::Min(ColPx, (W - 34.0 - LabPx) / float64(NP + 1));
        }
        float64 H = 30.0 + float64(NumRows) * Step + 26.0;
        float64 X = VW - Margin - W;                 // the side of the screen, never the middle
        TeamBar = Cast<UCrPanel>(WidgetBlueprint::CreateWidget(TSubclassOf<UUserWidget>(UCrPanel::StaticClass()), PC));
        if (TeamBar == nullptr)
            return;
        TeamBar.Build(float(X), float(Margin), float(W), float(H), NumRows, TitleSize, RowSize, float(Step));
        TeamBar.BuildGrid(NumRows, NP + 1, float(12.0 + LabPx), float(ColPx), float(Step), RowSize, float(W));
        TeamBar.AddToViewport(66);
        TeamBar.SetVisibility(ESlateVisibility::Collapsed);
        TeamBarPlayers = NP;
        TeamBarMaps = Maps;
        TeamBarVis = Vis;
        TeamBarLabW = LabW;
    }

    // Many players: one list on the side, a row per player with this map's time and the total.
    void BuildBigBoard(APlayerController PC, float64 VW, float64 VH, float64 Margin, int NP, bool bCompact)
    {
        int RowSize = bCompact ? 9 : 10;
        int NumRows = NP + 1;                        // header + players
        float64 Step = bCompact ? 14.5 : 16.0;
        float64 Fit = (VH - Margin * 2.0 - 60.0) / float64(NumRows);
        if (Fit < Step)
            Step = Fit;
        if (Step < 14.0)
            RowSize = 8;
        float64 CharPx = float64(RowSize) * 0.80;
        float64 LabPx = 20.0 * CharPx + 8.0;
        float64 ColPx = 9.0 * CharPx + 16.0;
        float64 W = 34.0 + LabPx + ColPx * 2.0;
        float64 H = 30.0 + float64(NumRows) * Step + 26.0;
        float64 X = VW - Margin - W;
        TeamBar = Cast<UCrPanel>(WidgetBlueprint::CreateWidget(TSubclassOf<UUserWidget>(UCrPanel::StaticClass()), PC));
        if (TeamBar == nullptr)
            return;
        TeamBar.Build(float(X), float(Margin), float(W), float(H), NumRows, bCompact ? 10 : 11, RowSize, float(Step));
        TeamBar.BuildGrid(NumRows, 2, float(12.0 + LabPx), float(ColPx), float(Step), RowSize, float(W));
        TeamBar.AddToViewport(66);
        TeamBar.SetVisibility(ESlateVisibility::Collapsed);
        TeamBarPlayers = NP;
        TeamBarMaps = 0;
    }

    // VERSUS: ordered by standing. SHARED: in the order people joined, no placements, the team total on top.
    void DrawBigBoard()
    {
        if (S == nullptr || TeamBar == nullptr || TeamBar.Rows.Num() < TeamBarPlayers + 1)
            return;
        bool bTeam = S.Mode == 1;
        TArray<int> Ord;
        if (bTeam)
        {
            for (int p = 0; p < S.Ids.Num(); p++)
                Ord.Add(p);
        }
        else
            Ord = OrderedRows();
        TeamBar.SetVisibility(ESlateVisibility::HitTestInvisible);
        FString Head = bTeam ? "TEAM " + CrTime(TeamTotalShown()) : "STANDINGS";
        if (S.bActive)
            Head += "  MAP " + CrI(S.Map >= 0 ? S.Map + 1 : 0) + "/" + CrI(S.Order.Num());
        TeamBar.SetLine(TeamBar.Title, Head, CrGold());
        TeamBar.SetLine(TeamBar.Rows[0], "PLAYER", CrGrey());
        TeamBar.SetCell(0, 0, "THIS MAP", CrGrey());
        TeamBar.SetCell(0, 1, "TOTAL", CrGrey());
        for (int r = 0; r < TeamBarPlayers; r++)
        {
            if (r >= Ord.Num())
            {
                TeamBar.SetLine(TeamBar.Rows[1 + r], "", CrWhite());
                TeamBar.SetCell(1 + r, 0, "", CrWhite());
                TeamBar.SetCell(1 + r, 1, "", CrWhite());
                continue;
            }
            int p = Ord[r];
            FString Nm = p < S.Names.Num() ? S.Names[p] : "";
            if (Nm.Len() == 0)
                Nm = "P" + CrI(p + 1);
            if (!bTeam)
                Nm = CrI(r + 1) + ". " + Nm;
            int Ms = 0;
            bool bLive = false;
            if (S.Map >= 0 && S.Map < S.Order.Num())
            {
                Ms = SplitOf(p, S.Map);
                if (Ms <= 0)
                {
                    Ms = PartialOf(p, S.Map) + LiveAccumOf(p);
                    bLive = S.bActive;
                }
            }
            FLinearColor C = CrWhite();
            if (IsDnf(p))
                C = CrRed();
            else if (bLive)
                C = CrAccent();
            FString Tail = IsDnf(p) ? " DNF" : (IsLate(p) ? " LATE" : (!bTeam && MissedBy(p) > 0 ? " -" + CrI(MissedBy(p)) : ""));
            TeamBar.SetLine(TeamBar.Rows[1 + r], CrEll(Nm, 20 - Tail.Len()) + Tail, C);
            TeamBar.SetCell(1 + r, 0, Ms > 0 ? CrSplit(Ms) : "--", C);
            TeamBar.SetCell(1 + r, 1, CrTime(TotalOf(p)), C);
        }
        FString Foot = SettingsPage.CrKeyBoardName() + " hide";
        if (Ord.Num() > TeamBarPlayers)
            Foot += "   +" + CrI(Ord.Num() - TeamBarPlayers) + " more";
        TeamBar.SetLine(TeamBar.Footer, Foot, CrGrey());
    }

    void DrawBoard()
    {
        if (S == nullptr)
            return;
        EnsureBoard();
        if (BoardKind() == 2)
        {
            DrawBigBoard();
            return;
        }
        if (S.Mode == 2)
        {
            DrawTeamsBoard();
            return;
        }
        if (S.Mode == 1)
        {
            DrawTeamBoard();        // one board, one team total: no per-player panels
            return;
        }
        if (TeamBar != nullptr)
            TeamBar.SetVisibility(ESlateVisibility::Collapsed);
        int N = S.Ids.Num();
        if (N > CR_PLAYERS)
            N = CR_PLAYERS;
        for (int p = 0; p < CR_PLAYERS; p++)
        {
            if (p >= BoardPanels.Num())
                break;
            UCrPanel P = BoardPanels[p];
            if (P == nullptr || P.Rows.Num() < PanelMaps)
                continue;
            if (p >= N)
            {
                P.SetVisibility(ESlateVisibility::Collapsed);
                continue;
            }
            P.SetVisibility(ESlateVisibility::HitTestInvisible);
            FString Nm = S.Names[p];
            FString Flags = "";
            if (IsDnf(p))
                Flags = "  DNF";
            else if (IsLate(p))
                Flags = "  LATE";
            FString ModeTag = S.Timing == 1 ? "  LEVEL TIMES" : "";
            P.SetLine(P.Title, Nm + Flags + ModeTag, IsDnf(p) ? CrRed() : CrGold());
            for (int m = 0; m < PanelMaps; m++)
            {
                if (m >= S.Order.Num())
                {
                    P.SetLine(P.Rows[m], "", CrWhite());
                    P.SetCell(m, 0, "", CrWhite());
                    continue;
                }
                FString Short = CrEll(ShortAt(m), 16);
                int Ms = SplitOf(p, m);
                FString Txt = "--";
                FLinearColor Col = CrDim();
                if (Ms > 0)
                {
                    Txt = CrSplit(Ms);
                    Col = CrWhite();
                }
                else if (m == S.Map && S.bActive)
                {
                    // accumulated across resets (partials of earlier visits + bank + attempt)
                    int Lv = PartialOf(p, S.Map) + LiveAccumOf(p);
                    Txt = Lv > 0 ? CrSplit(Lv) : "0:00.0";
                    Col = CrAccent();
                }
                else
                {
                    int Pt = PartialOf(p, m);
                    if (Pt > 0)
                    {
                        Txt = "DNF " + CrSplit(Pt);
                        Col = CrRed();
                    }
                }
                P.SetLine(P.Rows[m], Short, Col);
                P.SetCell(m, 0, Txt, Col);
            }
            FString Foot = "TOTAL  " + CrTime(TotalOf(p));
            if (IsDnf(p))
                Foot += "  DNF";
            if (p == 0)
                Foot += "   " + SettingsPage.CrKeyBoardName() + " hide";   // the real board key
            P.SetLine(P.Footer, Foot, CrGreen());
        }
    }

    // SHARED board: one narrow vertical panel, a row per map (team split + every player's split),
    // current map highlighted, and a TOTAL row. No ranking, no placement words (spec: one board).
    void DrawTeamBoard()
    {
        if (S == nullptr || TeamBar == nullptr)
            return;
        int NP = S.Ids.Num();
        if (NP > CR_PLAYERS)
            NP = CR_PLAYERS;
        if (TeamBarPlayers != NP || TeamBar.Rows.Num() < TeamBarVis + 2)
            return;                 // built for another shape: EnsureBoard rebuilds it on the next draw
        TeamBar.SetVisibility(ESlateVisibility::HitTestInvisible);
        int Count = S.Order.Num();
        int Cur = S.Map;
        int First = 0;
        if (Count > TeamBarVis)
        {
            First = Cur - TeamBarVis / 2;
            if (First < 0)
                First = 0;
            if (First > Count - TeamBarVis)
                First = Count - TeamBarVis;
        }
        FString Tag = S.Timing == 1 ? "  LEVEL TIMES" : "";
        if (S.bActive)
            Tag += "  MAP " + CrI(Cur >= 0 ? Cur + 1 : 0) + "/" + CrI(Count);
        TeamBar.SetLine(TeamBar.Title, "SHARED TEAM" + Tag, CrGold());
        // header: the column titles (label column + TEAM + one column per player)
        TeamBar.SetLine(TeamBar.Rows[0], "MAP", CrGrey());
        TeamBar.SetCell(0, 0, "TEAM", CrGrey());
        for (int p = 0; p < NP; p++)
        {
            FString Nm = p < S.Names.Num() ? S.Names[p] : "";
            if (Nm.Len() == 0)
                Nm = "P" + CrI(p + 1);
            TeamBar.SetCell(0, 1 + p, NP > 4 ? CrCut(Nm, TeamBarColW) : CrEll(Nm, TeamBarColW), CrGrey());
        }
        // one row per map, in order (pending maps ahead as dashes)
        for (int r = 0; r < TeamBarVis; r++)
        {
            int m = First + r;
            UTextBlock T = TeamBar.Rows[1 + r];
            if (m >= Count)
            {
                TeamBar.SetLine(T, "", CrWhite());
                for (int c = 0; c <= NP; c++)
                    TeamBar.SetCell(1 + r, c, "", CrWhite());
                continue;
            }
            bool bDone = MapDoneAt(m);
            bool bCur = m == S.Map;
            FLinearColor C = CrDim();
            if (bDone)
                C = CrWhite();
            if (bCur)
                C = CrAccent();
            TeamBar.SetLine(T, CrEll(CrI(m + 1) + " " + ShortAt(m), TeamBarLabW - 1), C);
            int TeamMs = bCur ? TeamLiveMap() : TeamMapTime(m);
            TeamBar.SetCell(1 + r, 0, TeamMs > 0 ? CrSplit(TeamMs) : "--", C);
            for (int p = 0; p < NP; p++)
            {
                int Ms = SplitOf(p, m);
                if (Ms <= 0 && bCur)
                    Ms = PartialOf(p, m) + LiveAccumOf(p);
                if (Ms <= 0)
                    Ms = PartialOf(p, m);
                FString Cell = "";
                if (Ms > 0)
                    Cell = CrSplit(Ms);
                else if (bDone || bCur)
                    Cell = "--";
                TeamBar.SetCell(1 + r, 1 + p, Cell, C);
            }
        }
        // TOTAL: the team total, then every player's own sum (who chipped in what)
        TeamBar.SetLine(TeamBar.Rows[1 + TeamBarVis], "TOTAL", CrGreen());
        TeamBar.SetCell(1 + TeamBarVis, 0, NP > 4 ? CrSplit(TeamTotalShown()) : CrTime(TeamTotalShown()), CrGreen());
        for (int p = 0; p < NP; p++)
            TeamBar.SetCell(1 + TeamBarVis, 1 + p, NP > 4 ? CrSplit(TotalOf(p)) : CrTime(TotalOf(p)), CrGreen());
        FString Foot = SettingsPage.CrKeyBoardName() + " hide";
        if (Count > TeamBarVis)
            Foot += "   maps " + CrI(First + 1) + "-" + CrI(First + TeamBarVis) + "/" + CrI(Count);
        TeamBar.SetLine(TeamBar.Footer, Foot, CrGrey());
    }
}
