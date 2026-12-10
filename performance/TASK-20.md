# Task 20 — Developer A vs. Developer B

## 1. Same result?

Rows returned by A: **419,597**  
Rows returned by B: **419,597**

Both queries returned the same number of rows.

To make sure the results are exactly the same, I can compare them using `EXCEPT` in both directions. If no rows are returned, the results are identical.

## 2. Actual execution plans

![Developer A plan](screenshots/01-dev-a-actual-plan.png)

![Developer B plan](screenshots/02-dev-b-actual-plan.png)

## 3. Operators

- **Gather Streams:** Combines results from parallel workers.
- **Adaptive Join:** Checks matching rows and can choose the join method during execution.
- **Index Scan:** Reads an index to get the required data.
- **Index Seek:** Looks for matching rows using an index.
- **Left Semi Join:** Checks if a matching enrollment exists.

SQL Server uses these operators to process the large number of rows efficiently.

## 4. Duplicate enrollments

**Developer A:**

Uses `DISTINCT` to remove duplicate students caused by multiple enrollments.

**Developer B:**

Uses `EXISTS` to check if a student has at least one enrollment. It returns each student only once.

Both queries avoid returning the same student multiple times.

## 5. Seek / Scan / Sort / Aggregate

| Operator | Table |
|---|---|
| Index Scan | StudentProfiles |
| Index Scan | Enrollments |
| Index Seek | Enrollments |
| Sort | Not found in the provided plan details |
| Aggregate | Not found in the provided plan details |

## 6. STATISTICS IO and TIME

![Developer A statistics](screenshots/03-dev-a-statistics-io-time.png)

![Developer B statistics](screenshots/04-dev-b-statistics-io-time.png)

Both queries had the same logical reads:

| Table | Logical reads |
|---|---:|
| Enrollments | 17,919 |
| StudentProfiles | 2,343 |
| **Total** | **20,262** |

Physical reads were different in some runs because of the cache.

## 7. Five runs after warm-up

| Run | Order | A elapsed (ms) | B elapsed (ms) |
|---|---|---:|---:|
| 1 | A → B | 1,919 | 6,660 |
| 2 | B → A | 1,843 | 13,239 |
| 3 | A → B | 1,908 | 1,824 |
| 4 | B → A | 1,914 | 1,841 |
| 5 | A → B | 1,888 | 2,406 |
| **Avg** | | **1,894.4** | **5,194** |

## 8. Comparison

| Metric | Developer A | Developer B |
|---|---:|---:|
| Returned rows | 419,597 | 419,597 |
| Logical reads | 20,262 | 20,262 |
| Physical reads (average) | 0 | 0.6 |
| Average CPU time (ms) | 2,295.6 | 2,286.8 |
| Average elapsed time (ms) | 1,894.4 | 5,194 |
| Main logical operator | Left Semi Join | Left Semi Join |
| Main physical operators | Adaptive Join, Index Scan, Index Seek, Gather Streams | Index Scan, Index Seek, Gather Streams |
| Estimated subtree cost | Not available | Not available |

## 9. Conclusion

Developer A had a lower average elapsed time in my tests.

Developer B had two very high times, which increased its average. However, both queries had the same logical reads and almost the same average CPU time.

The result may change if the database grows or the indexes change because SQL Server may choose a different execution plan.

**Based on these tests, Developer A was faster on average, but this does not mean it will always be faster.**