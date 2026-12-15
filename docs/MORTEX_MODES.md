# Mortex personality modes

The Settings > Mortex Kişiliği section exposes selectable profiles:

- **Hız:** concise answers; completion token budget is capped at 256 (or the lower user-configured limit).
- **Mortex:** default conversational personality.
- **Siber Güvenlik:** defensive security analysis, incident response and hardening.
- **Hacker:** authorized lab, terminal and administration workflows.
- **Açık Bulma:** authorized asset discovery and safe vulnerability assessment.
- **Dark Mortex:** the most capable combined persona for planning, reasoning, tool coordination and security review.

Dark Mortex does not grant extra system privileges. Security operations require a foreground confirmation through the existing sensitive-action gate. Network/port discovery is classified as sensitive. Approval is not transferable to another target or operation. Use only systems owned by the operator or covered by explicit authorization. The profile forbids credential theft, data exfiltration, persistence, destructive actions and denial-of-service.

Profiles are persisted using SharedPreferences. The selected profile is added to the AI system prompt for chat and agent requests.
