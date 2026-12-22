# Inactive clients

Client details → Make Inactive (confirmation required). A bike must be returned first. The default All Clients list, Active/Blocked/Due Soon filters and regular dashboard counts exclude inactive accounts. The Inactive filter/card provides access to them. Historical payment and message records, including their historical client filters, remain available.

Client details → Reactivate restores the previous status saved in `inactivePreviousStatus`. Previously blocked accounts remain blocked, and pending accounts still require onboarding/approval; no approval is bypassed. Unknown/missing previous status falls back to Pending Info. No existing records need migration.

Profile fields, document URLs/files, username, rental amount, next payment date and all history remain unchanged. Review the saved next payment date before starting a new rental. The service uses transactions to reject stale status actions and assigned bikes. Stale screens cannot unblock, assign a bike to or confirm a rental payment for an inactive account. Duplicate deactivation does not overwrite the saved prior status.

The updated Customer app allows login and displays an inactive notice with message/payment history, hiding current bike/rental/payment-due cards. Reactivation updates the screen through the existing account listener. Install both updated APKs before using the feature; old apps do not understand the new status.

No existing account was changed during implementation. Automated checks cover status restoration, retained data/history, filters, stale actions, the admin confirmation flow and inactive customer UI. Phone verification remains manual.
