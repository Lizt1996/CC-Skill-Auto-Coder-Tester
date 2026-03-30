# Efficiency Report — sort_floats

## Complexity Analysis

### merge(left, right)
- Time: O(n) — single pass through both arrays
- Space: O(n) — result list allocated

### sort_floats(arr)
- Time: T(n) = 2T(n/2) + O(n) → O(n log n) by Master Theorem
- Space: O(n log n) — recursion stack depth O(log n), each level allocates O(n)

## Bottleneck Identification

### Top Optimization Target: Space Complexity

Current implementation allocates new lists at every merge call.
For n=1000: ~10,000 list allocations across all recursive levels.

**Improvement:** In-place merge sort reduces auxiliary space from O(n log n) to O(log n)
(only recursion stack), at the cost of more complex merge logic (O(n²) in naive in-place).

### Second Target: Python Overhead

Python's built-in `list.sort()` uses Timsort (O(n log n), O(n) space) implemented in C —
roughly 10–50x faster than pure-Python merge sort for large n.

**Improvement:** For production use, replace with `sorted(arr)` or `arr.sort()`.

## Summary

| Module | Time | Space | Priority |
|---|---|---|---|
| merge | O(n) | O(n) | Low — already optimal |
| sort_floats | O(n log n) | O(n log n) | Medium — space can be reduced |

**Highest leverage improvement:** Switch to Python built-in `sorted()` for production.
**Best algorithmic improvement:** In-place merge sort to reduce space to O(log n).
