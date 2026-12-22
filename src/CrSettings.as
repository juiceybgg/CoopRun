// CrSettings.as - CoopRun SETTINGS module (integrated in CoopRun.as, spec: SPEC.md
// "Feature 2026-12-20 (user): SETTINGS button in the host menu").
//
// What it adds:
//   UCrSettingsSave   the "CoopRunSettings" save slot: shortcut key NAMES (FString), board size,
//                     chat standings flag, countdown seconds.
//   UCrSettingsPage   the settings page itself (a second small panel over the F10 menu): rows,
//                     Up/Down selection, F8 to change, rebind capture with Esc cancel, reset.
//
// The shortcut keys are stored as NAMES ("F10", "A", "0"), not pool indices: reordering the key
// pool later can never turn an old save into a different key. The pool is the same one Routebook
// offers (all of these EKeys names are already used by Routebook, so no new native name is needed).
//
// Integration into CoopRun.as is done (this file lives in src/ next to CoopRun.as; INTEGRATION.md
// keeps the record of the edits).

const FString CR_SET_SLOT = "CoopRunSettings";
const int CR_SET_VERSION = 1;
const int CR_SET_ROWS = 8;          // rows on the settings page

// ---- the saved settings ----------------------------------------------------------------------
UCLASS()
class UCrSettingsSave : USaveGame
{
    UPROPERTY()
    int Version = 0;                // 0 = written before this module (its fields get the defaults)
    UPROPERTY()
    FString KeyMenu = "F10";        // names from CrKeyPoolNames()
    UPROPERTY()
    FString KeyBoard = "F9";
    UPROPERTY()
    FString KeyProbe = "F4";
    UPROPERTY()
    int BoardSize = 0;              // 0 large (the current board), 1 compact
    UPROPERTY()
    bool bChatStandings = true;     // standings lines in chat (map lines + final ranking)
    UPROPERTY()
    int Countdown = 5;              // 0 = off, or 3 / 5 / 10 seconds of hold before GO
    UPROPERTY()
    bool bSharedSum = false;        // SHARED: a map's team time = false the longest player time, true all added up
    UPROPERTY()
    int LobbySize = 8;              // most players in a lobby we host: 8 (the game's own) / 12 / 16 / 24 / 32
}

// ---- the keys the mod's shortcuts can be set to ------------------------------------------------
// Parallel arrays (index i of one is index i of the other), same keys as Routebook's Settings > Keys.
TArray<FKey> CrKeyPool()
{
    TArray<FKey> K;
    K.Add(EKeys::F3);
    K.Add(EKeys::F4);
    K.Add(EKeys::F5);
    K.Add(EKeys::F6);
    K.Add(EKeys::F7);
    K.Add(EKeys::F8);
    K.Add(EKeys::F9);
    K.Add(EKeys::F10);
    K.Add(EKeys::A);
    K.Add(EKeys::B);
    K.Add(EKeys::C);
    K.Add(EKeys::D);
    K.Add(EKeys::E);
    K.Add(EKeys::F);
    K.Add(EKeys::G);
    K.Add(EKeys::H);
    K.Add(EKeys::I);
    K.Add(EKeys::J);
    K.Add(EKeys::K);
    K.Add(EKeys::L);
    K.Add(EKeys::M);
    K.Add(EKeys::N);
    K.Add(EKeys::O);
    K.Add(EKeys::P);
    K.Add(EKeys::Q);
    K.Add(EKeys::R);
    K.Add(EKeys::S);
    K.Add(EKeys::T);
    K.Add(EKeys::U);
    K.Add(EKeys::V);
    K.Add(EKeys::W);
    K.Add(EKeys::X);
    K.Add(EKeys::Y);
    K.Add(EKeys::Z);
    K.Add(EKeys::Zero);
    K.Add(EKeys::One);
    K.Add(EKeys::Two);
    K.Add(EKeys::Three);
    K.Add(EKeys::Four);
    K.Add(EKeys::Five);
    K.Add(EKeys::Six);
    K.Add(EKeys::Seven);
    K.Add(EKeys::Eight);
    K.Add(EKeys::Nine);
    K.Add(EKeys::Insert);
    K.Add(EKeys::Home);
    K.Add(EKeys::PageUp);
    K.Add(EKeys::PageDown);
    K.Add(EKeys::Period);
    K.Add(EKeys::Hyphen);
    return K;
}

TArray<FString> CrKeyPoolNames()
{
    TArray<FString> N;
    N.Add("F3");
    N.Add("F4");
    N.Add("F5");
    N.Add("F6");
    N.Add("F7");
    N.Add("F8");
    N.Add("F9");
    N.Add("F10");
    N.Add("A");
    N.Add("B");
    N.Add("C");
    N.Add("D");
    N.Add("E");
    N.Add("F");
    N.Add("G");
    N.Add("H");
    N.Add("I");
    N.Add("J");
    N.Add("K");
    N.Add("L");
    N.Add("M");
    N.Add("N");
    N.Add("O");
    N.Add("P");
    N.Add("Q");
    N.Add("R");
    N.Add("S");
    N.Add("T");
    N.Add("U");
    N.Add("V");
    N.Add("W");
    N.Add("X");
    N.Add("Y");
    N.Add("Z");
    N.Add("0");
    N.Add("1");
    N.Add("2");
    N.Add("3");
    N.Add("4");
    N.Add("5");
    N.Add("6");
    N.Add("7");
    N.Add("8");
    N.Add("9");
    N.Add("Insert");
    N.Add("Home");
    N.Add("PageUp");
    N.Add("PageDown");
    N.Add("Period");
    N.Add("Hyphen");
    return N;
}

// -1 = a name that is not in the pool (an old save, or a typo).
int CrKeyPoolIndex(FString Name)
{
    TArray<FString> N = CrKeyPoolNames();
    for (int i = 0; i < N.Num(); i++)
    {
        if (N[i] == Name)
            return i;
    }
    return -1;
}

FKey CrKeyByName(FString Name, FKey Fallback)
{
    int I = CrKeyPoolIndex(Name);
    if (I < 0)
        return Fallback;
    TArray<FKey> K = CrKeyPool();
    return K[I];
}

// F8 selects rows in the F10 menu and Up/Down move it: those can never be a shortcut.
// (Up/Down/Escape are not in the pool at all; F8 is.)
bool CrKeyReserved(FString Name)
{
    return Name == "F8";
}

// ---- the settings page -----------------------------------------------------------------------
// A second panel on top of the F10 menu (same look and keyboard: Up/Down, F8, the menu key or BACK).
// It owns the settings save and polls its own keys while it is open.
UCLASS()
class UCrSettingsPage : UUserWidget
{
    UCrSettingsSave Cfg;

    UCanvasPanel Root;
    UCanvasPanel Panel;
    UCanvasPanelSlot PanelSlot;
    UTextBlock Title;
    TArray<UTextBlock> Labels;
    TArray<UTextBlock> Values;
    UImage Hover;
    UTextBlock Footer;
    FSlateFontInfo BaseFont;
    bool bBuilt = false;

    bool bOpen = false;
    int Sel = 0;
    int ListenRow = -1;             // key row (0..2) waiting for a press, -1 = not listening
    TArray<bool> ListenWas;         // key states at the last poll: own edge detection
    bool bEscWas = false;
    FString Notice = "";
    float64 NoticeAt = 0;
    bool bChanged = false;          // a setting changed this poll (the menu footer must refresh)
    bool bProbeOn = false;          // the probe state, set by the menu each poll (PROBE row)
    bool bProbeToggle = false;      // the PROBE row was activated (the menu toggles and clears it)

    // ---- values CoopRun.as reads ---------------------------------------------------------------
    FString CrValid(FString V, FString Def)
    {
        if (CrKeyPoolIndex(V) < 0 || CrKeyReserved(V))
            return Def;
        return V;
    }

    FString CrKeyMenuName() { return CrValid(Cfg != nullptr ? Cfg.KeyMenu : "", "F10"); }
    FString CrKeyBoardName() { return CrValid(Cfg != nullptr ? Cfg.KeyBoard : "", "F9"); }
    FString CrKeyProbeName() { return CrValid(Cfg != nullptr ? Cfg.KeyProbe : "", "F4"); }
    FKey CrKeyMenu() { return CrKeyByName(CrKeyMenuName(), EKeys::F10); }
    FKey CrKeyBoard() { return CrKeyByName(CrKeyBoardName(), EKeys::F9); }
    FKey CrKeyProbe() { return CrKeyByName(CrKeyProbeName(), EKeys::F4); }
    int CrBoardSize() { return Cfg != nullptr ? Cfg.BoardSize : 0; }
    bool CrChatStandings() { return Cfg != nullptr ? Cfg.bChatStandings : true; }
    int CrCountdown()
    {
        if (Cfg == nullptr)
            return 5;
        if (Cfg.Countdown != 0 && Cfg.Countdown != 3 && Cfg.Countdown != 5 && Cfg.Countdown != 10)
            return 5;
        return Cfg.Countdown;
    }

    // Changed on the menu itself (TEAM TIME), kept with the settings.
    void CrToggleSum()
    {
        if (Cfg == nullptr)
            return;
        Cfg.bSharedSum = !Cfg.bSharedSum;
        CrSave();
    }

    bool CrSharedSum() { return Cfg != nullptr && Cfg.bSharedSum; }

    int CrLobbySize()
    {
        if (Cfg == nullptr)
            return 8;
        int L = Cfg.LobbySize;
        if (L != 12 && L != 16 && L != 24 && L != 32)
            return 8;
        return L;
    }

    // The F10 menu footer with the real key names (replaces the hard-coded "F10 close ...").
    FString CrMenuFooter()
    {
        return CrKeyMenuName() + " close   Up/Down choose   F8 change   " + CrKeyBoardName() + " board";
    }

    // The PROBE row asks the menu to toggle the probe (the page does not own it).
    bool CrTakeProbeToggle()
    {
        bool b = bProbeToggle;
        bProbeToggle = false;
        return b;
    }

    // ---- load / save ---------------------------------------------------------------------------
    void CrLoad()
    {
        UCrSettingsSave S = Cast<UCrSettingsSave>(Gameplay::LoadGameFromSlot(CR_SET_SLOT, 0));
        if (S == nullptr)
            S = Cast<UCrSettingsSave>(Gameplay::CreateSaveGameObject(TSubclassOf<USaveGame>(UCrSettingsSave::StaticClass())));
        if (S == nullptr)
            return;
        if (S.Version < CR_SET_VERSION)
        {
            // a save from before this module: the new fields get their defaults
            S.KeyMenu = CrValid(S.KeyMenu, "F10");
            S.KeyBoard = CrValid(S.KeyBoard, "F9");
            S.KeyProbe = CrValid(S.KeyProbe, "F4");
            S.BoardSize = 0;
            S.bChatStandings = true;
            S.Countdown = 5;
            S.Version = CR_SET_VERSION;
        }
        Cfg = S;
    }

    void CrSave()
    {
        if (Cfg != nullptr)
            Gameplay::SaveGameToSlot(Cfg, CR_SET_SLOT, 0);
    }

    // ---- open / close --------------------------------------------------------------------------
    void CrEnsure(APlayerController PC)
    {
        if (Cfg == nullptr)
            CrLoad();
        if (bBuilt || PC == nullptr)
            return;
        CrBuild(PC);
    }

    void CrOpen()
    {
        bOpen = true;
        Sel = 0;
        ListenRow = -1;
        Notice = "";
        if (bBuilt)
            SetVisibility(ESlateVisibility::HitTestInvisible);
        CrRefresh();
    }

    void CrClose()
    {
        bOpen = false;
        ListenRow = -1;
        if (bBuilt)
            SetVisibility(ESlateVisibility::Collapsed);
    }

    bool CrIsOpen() { return bOpen; }
    bool CrListening() { return ListenRow >= 0; }

    // ---- input ---------------------------------------------------------------------------------
    // Own edge detection (the poll runs on a timer, WasInputKeyJustPressed would miss presses).
    bool CrEdge(APlayerController PC, FKey K, bool& Was)
    {
        bool bDown = PC.IsInputKeyDown(K);
        bool bEdge = bDown && !Was;
        Was = bDown;
        return bEdge;
    }

    // Called every menu poll while the page is open. Up/Down/select reuse the menu's own edge
    // states, so closing the page never fires a stale edge on the menu. Returns true when a
    // setting changed (the menu footer shows key names).
    bool CrPoll(APlayerController PC, bool& WasUp, bool& WasDown, bool& WasSelect)
    {
        bChanged = false;
        if (!bOpen || PC == nullptr)
            return false;
        float64 Now = Gameplay::GetRealTimeSeconds();
        if (Notice != "" && Now >= NoticeAt)
        {
            Notice = "";
            CrRefresh();
        }
        if (ListenRow >= 0)
        {
            if (CrListen(PC))
                CrRefresh();
            return bChanged;
        }
        if (CrEdge(PC, EKeys::Down, WasDown))
        {
            Sel++;
            if (Sel >= CR_SET_ROWS)
                Sel = 0;
            CrRefresh();
        }
        if (CrEdge(PC, EKeys::Up, WasUp))
        {
            Sel--;
            if (Sel < 0)
                Sel = CR_SET_ROWS - 1;
            CrRefresh();
        }
        if (CrEdge(PC, EKeys::F8, WasSelect))
            CrActivate(PC);
        return bChanged;
    }

    void CrActivate(APlayerController PC)
    {
        if (Sel == 4 || Sel == 5)
        {
            CrStartListen(PC, Sel - 4);
            CrRefresh();
            return;
        }
        if (Cfg == nullptr)
            return;
        if (Sel == 3)
            Cfg.BoardSize = Cfg.BoardSize == 1 ? 0 : 1;
        else if (Sel == 2)
            Cfg.bChatStandings = !Cfg.bChatStandings;
        else if (Sel == 0)
        {
            // Off / 3 / 5 / 10 (default 5)
            if (Cfg.Countdown == 0)
                Cfg.Countdown = 3;
            else if (Cfg.Countdown == 3)
                Cfg.Countdown = 5;
            else if (Cfg.Countdown == 5)
                Cfg.Countdown = 10;
            else
                Cfg.Countdown = 0;
        }
        else if (Sel == 1)
        {
            // 8 / 12 / 16 / 24 / 32 (default 8)
            int L = CrLobbySize();
            if (L == 8)
                Cfg.LobbySize = 12;
            else if (L == 12)
                Cfg.LobbySize = 16;
            else if (L == 16)
                Cfg.LobbySize = 24;
            else if (L == 24)
                Cfg.LobbySize = 32;
            else
                Cfg.LobbySize = 8;
        }
        else if (Sel == 6)
            CrDefaults();
        else if (Sel == 7)
        {
            CrClose();
            return;
        }
        else
            return;
        CrChanged();
    }

    void CrDefaults()
    {
        if (Cfg == nullptr)
            return;
        Cfg.KeyMenu = "F10";
        Cfg.KeyBoard = "F9";
        Cfg.KeyProbe = "F4";
        Cfg.BoardSize = 0;
        Cfg.bChatStandings = true;
        Cfg.Countdown = 5;
        Cfg.LobbySize = 8;
        Notice = "Defaults restored";
        NoticeAt = Gameplay::GetRealTimeSeconds() + 3.0;
    }

    void CrChanged()
    {
        CrSave();
        bChanged = true;
        CrRefresh();
    }

    // ---- rebind capture ------------------------------------------------------------------------
    void CrStartListen(APlayerController PC, int Row)
    {
        ListenRow = Row;
        ListenWas.Empty();
        TArray<FKey> Pool = CrKeyPool();
        for (int i = 0; i < Pool.Num(); i++)
            ListenWas.Add(PC != nullptr && PC.IsInputKeyDown(Pool[i]));
        bEscWas = PC != nullptr && PC.IsInputKeyDown(EKeys::Escape);
    }

    // The first newly pressed allowed key becomes the row's key. Duplicates are rejected, Esc
    // cancels. Returns true when the notice or a value changed.
    bool CrListen(APlayerController PC)
    {
        bool bEscDown = PC.IsInputKeyDown(EKeys::Escape);
        if (bEscDown && !bEscWas)
        {
            ListenRow = -1;
            Notice = "Key not changed";
            NoticeAt = Gameplay::GetRealTimeSeconds() + 3.0;
            return true;
        }
        bEscWas = bEscDown;
        TArray<FKey> Pool = CrKeyPool();
        TArray<FString> Names = CrKeyPoolNames();
        for (int i = 0; i < Pool.Num() && i < ListenWas.Num(); i++)
        {
            bool bDown = PC.IsInputKeyDown(Pool[i]);
            bool bNew = bDown && !ListenWas[i];
            ListenWas[i] = bDown;
            if (!bNew)
                continue;
            FString Got = Names[i];
            if (CrKeyReserved(Got))
            {
                Notice = Got + " is the select key";
                NoticeAt = Gameplay::GetRealTimeSeconds() + 3.0;
                return true;
            }
            int Owner = CrKeyOwner(Got, ListenRow);
            if (Owner >= 0)
            {
                Notice = Got + " is " + CrKeyOwnerName(Owner);
                NoticeAt = Gameplay::GetRealTimeSeconds() + 3.0;
                return true;
            }
            if (Cfg == nullptr)
                return true;
            if (ListenRow == 0)
                Cfg.KeyMenu = Got;
            else
                Cfg.KeyBoard = Got;
            ListenRow = -1;
            CrSave();
            bChanged = true;
            Notice = "Key: " + Got;
            NoticeAt = Gameplay::GetRealTimeSeconds() + 3.0;
            return true;
        }
        return false;
    }

    // Which other shortcut row already has this key (-1 = free).
    int CrKeyOwner(FString Name, int Except)
    {
        if (Except != 0 && CrKeyMenuName() == Name)
            return 0;
        if (Except != 1 && CrKeyBoardName() == Name)
            return 1;
        return -1;
    }

    FString CrKeyOwnerName(int Row)
    {
        if (Row == 0)
            return "the menu key";
        return "the board key";
    }

    // ---- drawing -------------------------------------------------------------------------------
    void CrRow(int R, FString Label, FString Value, bool bListening)
    {
        if (R >= Labels.Num() || R >= Values.Num())
            return;
        bool bSel = R == Sel;
        FLinearColor LC = bSel ? CrAccent() : CrWhite();
        if (bListening)
            LC = CrGold();
        FString Mark = bSel ? "> " : "  ";
        SetLine(Labels[R], Mark + Label, LC);
        FString V = Value;
        if (bListening)
            V = "press a key";
        SetLine(Values[R], V, bSel ? CrWhite() : CrGrey());
    }

    void CrRefresh()
    {
        if (!bBuilt)
            return;
        int C = CrCountdown();
        int L = CrLobbySize();
        CrRow(0, "COUNTDOWN", C == 0 ? "Off" : f"{C} seconds", false);
        CrRow(1, "LOBBY SIZE", L == 8 ? "8 players (normal)" : f"{L} players", false);
        CrRow(2, "TIMES IN CHAT", CrChatStandings() ? "After every map" : "Only the winner at the end", false);
        CrRow(3, "BOARD SIZE", CrBoardSize() == 1 ? "Small" : "Large", false);
        CrRow(4, "MENU KEY", CrKeyMenuName(), ListenRow == 0);
        CrRow(5, "BOARD KEY", CrKeyBoardName(), ListenRow == 1);
        CrRow(6, "RESET SETTINGS", "", false);
        CrRow(7, "BACK", "", false);
        if (Hover != nullptr)
        {
            Cast<UCanvasPanelSlot>(Hover.Slot).SetPosition(FVector2D(8, 46 + Sel * 26));
            Hover.SetVisibility(ESlateVisibility::HitTestInvisible);
        }
        FString Foot = "";
        float64 Now = Gameplay::GetRealTimeSeconds();
        if (ListenRow >= 0)
            Foot = "Press a key   Esc cancels";
        else if (Notice != "" && Now < NoticeAt)
            Foot = Notice;
        else
            Foot = CrKeyMenuName() + " back   Up/Down choose   F8 change";
        SetLine(Footer, Foot, CrGrey());
    }

    // The window has another size: back to the middle.
    void CrPlace()
    {
        if (!bBuilt || PanelSlot == nullptr)
            return;
        FVector2D VS = WidgetLayout::GetViewportSize();
        float64 Sc = WidgetLayout::GetViewportScale();
        if (Sc <= 0.01)
            Sc = 1.0;
        PanelSlot.SetPosition(FVector2D((VS.X / Sc - 640.0) * 0.5, (VS.Y / Sc - 290.0) * 0.5));
    }

    void CrBuild(APlayerController PC)
    {
        FVector2D VS = WidgetLayout::GetViewportSize();
        float64 Sc = WidgetLayout::GetViewportScale();
        if (Sc <= 0.01)
            Sc = 1.0;
        float64 W = 640.0;
        float64 H = 290.0;
        float64 X = (VS.X / Sc - W) * 0.5;
        float64 Y = (VS.Y / Sc - H) * 0.5;
        Root = Cast<UCanvasPanel>(ConstructWidget(TSubclassOf<UWidget>(UCanvasPanel::StaticClass())));
        if (Root == nullptr)
            return;
        SetRootWidget(Root);
        BaseFont = CrFindFont();
        Panel = Cast<UCanvasPanel>(ConstructWidget(TSubclassOf<UWidget>(UCanvasPanel::StaticClass())));
        PanelSlot = Root.AddChildToCanvas(Panel);
        FAnchors Corner;
        Corner.Minimum = FVector2D(0, 0);
        Corner.Maximum = FVector2D(0, 0);
        PanelSlot.SetAnchors(Corner);
        PanelSlot.SetAlignment(FVector2D(0, 0));
        PanelSlot.SetPosition(FVector2D(X, Y));
        PanelSlot.SetSize(FVector2D(W, H));
        UImage Card = CrAddRect(FLinearColor(0.012, 0.014, 0.018, 0.86), 0, 0, W, H);
        CrRound(Card, 12.0, FLinearColor(1, 1, 1, 0.08));
        Title = CrAddText("SETTINGS", 16, CrGold(), 12, 8);
        // Fixed columns: labels left at 16, values in their own column at 300 (never overlapping).
        for (int r = 0; r < CR_SET_ROWS; r++)
        {
            Labels.Add(CrAddText("", 11, CrWhite(), 16, 50 + r * 26));
            Values.Add(CrAddText("", 11, CrGrey(), 300, 50 + r * 26));
        }
        Hover = CrAddRect(FLinearColor(0.45, 0.80, 0.85, 0.14), 8, 46, W - 16, 24);
        Hover.SetVisibility(ESlateVisibility::Collapsed);
        Footer = CrAddText("", 10, CrGrey(), 12, H - 18);
        AddToViewport(72);
        bBuilt = true;
        SetVisibility(bOpen ? ESlateVisibility::HitTestInvisible : ESlateVisibility::Collapsed);
        CrRefresh();
    }

    FSlateFontInfo CrFindFont()
    {
        UTextBlock Plain = Cast<UTextBlock>(ConstructWidget(TSubclassOf<UWidget>(UTextBlock::StaticClass())));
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
    void CrRound(UImage Img, float Radius, FLinearColor Outline)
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

    UImage CrAddRect(FLinearColor Color, float X, float Y, float SX, float SY)
    {
        UImage Img = Cast<UImage>(ConstructWidget(TSubclassOf<UWidget>(UImage::StaticClass())));
        Img.SetColorAndOpacity(Color);
        UCanvasPanelSlot S = Panel.AddChildToCanvas(Img);
        S.SetPosition(FVector2D(X, Y));
        S.SetSize(FVector2D(SX, SY));
        return Img;
    }

    UTextBlock CrAddText(FString Value, int Size, FLinearColor Color, float X, float Y)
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

    void SetLine(UTextBlock T, FString Value, FLinearColor C)
    {
        if (T == nullptr)
            return;
        T.SetText(FText::FromString(Value));
        T.SetColorAndOpacity(FSlateColor(C));
    }
}
