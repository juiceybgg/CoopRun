// STAND-IN for the game's Chat/ChatMapCommands.as - compile-time only.
// merge.py drops this module; calls bind to the real free functions by name + signature
// (checked against the 27509230 stock cache: ChatMap_HostExecute rec 0xead8).
// The host-side map command: Kind Map=3 loads LevelAssetName (an asset name like Gold_racetrack),
// Next=4 moves on like /next. Feedback gets the game's own refusal/notice text.
bool ChatMap_HostExecute(EMapChangeRequestKind Kind, const FString& LevelAssetName, const FString& AnnouncementPrefix, FString& Feedback)
{
    return false;
}
