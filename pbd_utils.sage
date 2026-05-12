"""
Utility functions for the PBD matrix permutation algorithm.
"""


def find_column_with_max_nonzero(matrix, size):
    """
    Return the column index with the largest number of nonzero entries
    in the leading submatrix matrix[0:size, 0:size].

    Args:
        matrix: A SageMath matrix.
        size: The size of the leading submatrix.

    Returns:
        The selected column index, or None if the submatrix size is invalid.
    """
    if size <= 0:
        return None

    best_column = None
    max_nonzero_count = -1

    for column in range(size):
        nonzero_count = sum(
            1
            for row in range(size)
            if matrix[row, column] != 0
        )

        if nonzero_count > max_nonzero_count:
            max_nonzero_count = nonzero_count
            best_column = column

    return best_column


def build_row_permutation_matrix(row_order):
    """
    Build the row permutation matrix P_row.

    The list row_order contains the original row index placed at each new row
    position. Therefore, P_row * A reorders the rows of A according to row_order.
    """
    size = len(row_order)
    permutation_matrix = matrix(ZZ, size, size, 0)

    for new_row, original_row in enumerate(row_order):
        permutation_matrix[new_row, original_row] = 1

    return permutation_matrix


def build_column_permutation_matrix(column_order):
    """
    Build the column permutation matrix P_col.

    The list column_order contains the original column index placed at each new
    column position. Therefore, A * P_col reorders the columns of A according to
    column_order.
    """
    size = len(column_order)
    permutation_matrix = matrix(ZZ, size, size, 0)

    for new_column, original_column in enumerate(column_order):
        permutation_matrix[original_column, new_column] = 1

    return permutation_matrix
