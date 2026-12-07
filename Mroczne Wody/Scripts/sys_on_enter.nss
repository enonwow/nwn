// sys_on_enter.nss — module OnClientEnter hook for Mroczne Wody
// Ensures the campaign DB records the player on first login.
// No separate player-registration table is needed; fish_log is keyed by UUID.

void main()
{
    // Nothing to register — fish_log entries are inserted per-catch.
    // This hook is a placeholder kept for future use (e.g. granting starter rod).
}
