# UPDATE

## 2026-12-07
Added: first release (0.1.0).
Added: `even` records one step of an order (ask, link, paid, canc, expd) and `load` records a file of steps, all-or-nothing, safe to repeat.
Added: wrong steps are refused; a payment with another amount is flagged, never marked paid; each payOS order code is used once.
Added: every step gives the chat message to send (link, thank-you, cancel, expiry), from settings you can change.
Added: `list` and `show` show orders by state and one order with every step; `outb` hands each change to other apps; `stat` counts orders and money received.
