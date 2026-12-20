// STAND-IN for the game's Chat/ChatTypes.as - compile-time only (merge.py drops it, binds by name).
enum EChatMessageType
{
    Player,
    PlayerAction,
    System
}

// Chat.ChatTypes (27509230): what a map change request asks for.
enum EMapChangeRequestKind
{
    Random,
    RandomMain,
    RandomBSide,
    Map,
    Next,
    RandomWorkshop,
    Weekly
}

struct FChatMessage
{
    int64 PlayerId;
    FString PlayerName;
    FString Message;
    FDateTime Timestamp;
    EChatMessageType Type;
    FString BubbleOverride;
}
