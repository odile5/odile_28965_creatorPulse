# SQL Trace & TKPROF Guide + Comparison Template (Phase VI)

## Steps to Run & Format Traces
1. Connect to `WED_28965_ODILE_CP_DB` as `ODILE_ADMIN` in SQL*Plus or SQLcl.
2. Execute `trace/01_trace_setup_and_tx_a.sql` (Transaction A: simple single-row / scalar check).
3. Execute `trace/02_trace_tx_b_complex.sql` (Transaction B: multi-table join + window functions) and note the `Default Trace File` path (or locate matching `CP_TX_A_SINGLE_LOOKUP` and `CP_TX_B_WINDOW_ANALYTICS` `.trc` files in the diagnostic trace directory).
4. Run `tkprof` on both trace files from the OS shell:
   ```bash
   tkprof <trace_file_tx_a.trc> tx_a_report.prf sys=no sort=prsela,exeela,fchela
   tkprof <trace_file_tx_b.trc> tx_b_report.prf sys=no sort=prsela,exeela,fchela
   ```
5. Record the **actual** numbers from `tx_a_report.prf` and `tx_b_report.prf` below (do not invent values).

## TKPROF Comparison Template (Fill From Actual `.prf` Output)

| Metric | Transaction A (Single-Row / Scalar) | Transaction B (Window Analytics) | Observations / Tuning Notes |
|---|---|---|---|
| **Parse Count** | Pending TKPROF run | Pending TKPROF run | Compare hard vs. soft parses |
| **Parse CPU / Elapsed Time** | Pending TKPROF run | Pending TKPROF run | Record exact seconds from `.prf` |
| **Execute Count** | Pending TKPROF run | Pending TKPROF run | Compare execution calls |
| **Execute CPU / Elapsed Time** | Pending TKPROF run | Pending TKPROF run | Record exact seconds from `.prf` |
| **Fetch Count** | Pending TKPROF run | Pending TKPROF run | Compare row-fetch roundtrips |
| **Fetch CPU / Elapsed Time** | Pending TKPROF run | Pending TKPROF run | Record exact seconds from `.prf` |
| **Rows Processed / Returned** | Pending TKPROF run | Pending TKPROF run | Compare 1 row vs. multirow set |
