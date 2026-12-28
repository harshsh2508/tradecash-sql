# TradeCash | Invoice payment analysis

How often do buyers pay late when they dispute an invoice? This SQL study covers 2,400 synthetic invoices.

| Invoice status | Invoices | Paid late | Late rate |
| --- | ---: | ---: | ---: |
| Disputed | 256 | 153 | 59.8% |
| Undisputed | 2,144 | 620 | 28.9% |

The gap suggests a useful question for collections teams. How much time passes between a dispute being raised and resolved? The data show an association and cannot establish causality.

## Run with the SQLite command line

The source dataset is excluded. Supply history.csv with columns Invoice, Due (YYYY-MM-DD), Dispute and Late (both 0 or 1). From the repository directory, open `sqlite3 :memory:` and enter

```
.mode csv
.import history.csv history
.read TradeCash_Segmentation.sql
```

The [queries](TradeCash_Segmentation.sql) check invoice uniqueness and binary flags, compare segments and use LAG to track changes by due month. Late means payment after the due date. The rates count invoices equally, regardless of value.
