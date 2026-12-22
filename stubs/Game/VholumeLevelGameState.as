// STAND-IN for the game's own Game/VholumeLevelGameState.as - compile-time only.
// Declares just the members the mod uses; merge.py drops this module and binds by name + signature.
// Superset of the stand-in other mods use (same lines) so the installer's stand-in union is happy.

struct FPlayerIdentity
{
    int64 PlayerId;
    FString PlayerName;
}

struct FPlayerSyncedData
{
    FPlayerIdentity PlayerIdentity;
    FTimespan Time;
    float64 CurrentSpeed;
    float64 CurrentHorizontalSpeed;
    bool IsFinished;
    bool bIsTyping;
    bool bIsPaused;
    int64 SpectatingPlayerId;
    FTimespan SessionBestTime;
    bool bHasSessionBestTime;
}

UCLASS()
class AVholumeLevelGameState : AGameStateBase
{
    // Must be declared Replicated like the real property; a plain UPROPERTY() here crashes VHOLUME at launch.
    UPROPERTY(Replicated)
    TArray<FPlayerSyncedData> PlayerSyncDatas;

    // Local chat log (host broadcasts arrive here on every client).
    UPROPERTY()
    TArray<FChatMessage> ChatHistory;

    UFUNCTION()
    void BroadcastSystemMessage(FString Text) {}

    UFUNCTION()
    int64 GetHostPlayerId() const { return 0; }

    UFUNCTION()
    bool IsLocalMulticastTarget(int64 PlayerId) { return false; }

    // Host-only (replicated to everyone); pass a player id.
    UFUNCTION()
    void SetPlayerFrozen(int64 PlayerId, bool bFrozen) {}

    // Host: true once that player's own game has answered the last freeze or unfreeze.
    UFUNCTION()
    bool IsPlayerFrozenConfirmed(int64 PlayerId) { return false; }

    UFUNCTION()
    void RestartPlayerRun(int64 PlayerId) {}

    // Host 5 s countdown toast at the start of a map (fixed text: a number per second, then "Go!").
    UFUNCTION()
    void StartCountdown(int Seconds) {}

    UFUNCTION()
    void SetModSessionNoSubmit(int64 PlayerId) {}

    UFUNCTION()
    void BroadcastPlayerActionMessage(int64 PlayerId, FString PlayerName, FString Action, FString Bubble) {}

    // Host-only teleport: set a player's training checkpoint, then send them to it.
    UFUNCTION()
    void SetTrainingCheckpointForPlayer(int64 PlayerId, FVector Location, FRotator Rotation) {}

    UFUNCTION()
    void RestoreTrainingCheckpointForPlayer(int64 PlayerId) {}
}
