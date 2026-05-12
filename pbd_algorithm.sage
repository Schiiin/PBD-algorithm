"""
Implementation of the PBD algorithm for row and column permutations.

The algorithm searches for a permutation of rows and columns that reveals
block structure in a square matrix.
"""

from collections import defaultdict
from copy import copy
from itertools import combinations

load("pbd_utils.sage")


def _zero_positions(vector):
    """Return the indices of zero entries in a vector."""
    return tuple(index for index, value in enumerate(vector) if value == 0)


def _find_groups_with_common_zeros(row_vectors, zero_count, min_group_size):
    """
    Find groups of rows with at least zero_count common zero positions.

    Args:
        row_vectors: A dictionary {row_index: row_vector}.
        zero_count: The required number of common zero positions.
        min_group_size: The minimum acceptable group size.

    Returns:
        A list of row groups, or None if no suitable groups are found.
    """
    groups_by_zero_positions = defaultdict(list)

    for row_index, vector in row_vectors.items():
        for positions in combinations(_zero_positions(vector), zero_count):
            groups_by_zero_positions[positions].append(row_index)

    groups = []
    used_rows = set()

    for candidate_rows in groups_by_zero_positions.values():
        group = []

        for row_index in candidate_rows:
            if row_index not in used_rows:
                group.append(row_index)
                used_rows.add(row_index)

        if len(group) > 1:
            groups.append(sorted(group))

    if min_group_size is not None:
        groups = [group for group in groups if len(group) >= min_group_size]

    return groups or None


def _find_rows_with_enough_zeros(matrix, size, zero_count):
    """Return rows of the leading submatrix with at least zero_count zeros."""
    rows = []

    for row in range(size):
        current_zero_count = sum(
            1
            for value in matrix[row][:size]
            if value == 0
        )

        if current_zero_count >= zero_count:
            rows.append(row)

    return rows


def _move_zeros_to_right(matrix, size, column_order):
    """
    Move zero entries of the selected last row to the right by swapping columns.
    """
    while True:
        row_prefix = matrix[size - 1][:size]

        first_nonzero = next(
            (index for index, value in enumerate(row_prefix) if value != 0),
            None,
        )
        last_zero = next(
            (size - 1 - index for index, value in enumerate(reversed(row_prefix)) if value == 0),
            None,
        )

        if first_nonzero is None or last_zero is None or last_zero <= first_nonzero:
            return first_nonzero

        matrix.swap_columns(first_nonzero, last_zero)
        column_order[first_nonzero], column_order[last_zero] = (
            column_order[last_zero],
            column_order[first_nonzero],
        )


def transform_matrix_pbd(matrix, make_copy=True):
    """
    Transform a matrix using the PBD algorithm.

    Args:
        matrix: A square SageMath matrix.
        make_copy: If True, the input matrix is not modified.

    Returns:
        transformed_matrix: The transformed matrix.
        row_order: The row order after transformation, using zero-based indices.
        column_order: The column order after transformation, using zero-based indices.
    """
    if matrix.nrows() != matrix.ncols():
        raise ValueError("The PBD algorithm can be applied only to square matrices.")

    transformed_matrix = copy(matrix) if make_copy else matrix

    row_order = list(range(transformed_matrix.nrows()))
    column_order = list(range(transformed_matrix.ncols()))

    active_size = transformed_matrix.nrows()
    group_size = 1

    while active_size - group_size != 0:
        required_zero_count = active_size - group_size
        candidate_rows = _find_rows_with_enough_zeros(
            transformed_matrix,
            active_size,
            required_zero_count,
        )

        selected_rows = []

        if group_size == 1 and candidate_rows:
            selected_rows = [candidate_rows[-1]]
        elif group_size > 1 and candidate_rows:
            row_vectors = {
                row: transformed_matrix[row][:active_size]
                for row in candidate_rows
            }
            row_groups = _find_groups_with_common_zeros(
                row_vectors,
                required_zero_count,
                group_size,
            )

            if row_groups:
                selected_rows = row_groups[0][:group_size]

        if not selected_rows:
            group_size += 1
            continue

        for row in reversed(selected_rows):
            target_row = active_size - 1

            if row != target_row:
                transformed_matrix.swap_rows(row, target_row)
                row_order[row], row_order[target_row] = row_order[target_row], row_order[row]

            first_nonzero = _move_zeros_to_right(
                transformed_matrix,
                active_size,
                column_order,
            )

            if first_nonzero is None:
                best_column = find_column_with_max_nonzero(transformed_matrix, active_size)

                if best_column is not None and best_column != target_row:
                    transformed_matrix.swap_columns(best_column, target_row)
                    column_order[best_column], column_order[target_row] = (
                        column_order[target_row],
                        column_order[best_column],
                    )

            active_size -= 1

        group_size = 1

    return transformed_matrix, row_order, column_order
