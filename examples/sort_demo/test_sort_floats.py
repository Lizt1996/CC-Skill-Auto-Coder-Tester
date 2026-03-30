import pytest
from sort_floats import merge, sort_floats

# --- Module 1: merge ---

def test_merge_basic():
    assert merge([1.0], [2.0]) == [1.0, 2.0]

def test_merge_interleaved():
    assert merge([1.0, 3.0], [2.0, 4.0]) == [1.0, 2.0, 3.0, 4.0]

def test_merge_empty_left():
    assert merge([], [1.0]) == [1.0]

def test_merge_empty_right():
    assert merge([1.0], []) == [1.0]

# --- Module 2: sort_floats ---

def test_sort_empty():
    assert sort_floats([]) == []

def test_sort_single():
    assert sort_floats([3.14]) == [3.14]

def test_sort_basic():
    assert sort_floats([3.0, 1.0, 2.0]) == [1.0, 2.0, 3.0]

def test_sort_duplicates():
    assert sort_floats([2.5, 2.5, 1.0]) == [1.0, 2.5, 2.5]

def test_sort_already_sorted():
    assert sort_floats([1.0, 2.0, 3.0]) == [1.0, 2.0, 3.0]

def test_sort_reverse_sorted():
    assert sort_floats([5.0, 4.0, 3.0, 2.0, 1.0]) == [1.0, 2.0, 3.0, 4.0, 5.0]
