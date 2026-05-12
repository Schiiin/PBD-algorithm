"""
Main entry point for the PBD algorithm.
"""
load("pbd_algorithm.sage")
load("pbd_visualization.sage")


def PBD(matrix, show_plots=True, save_plots=False, output_prefix="pbd_matrix"):
    """
    Run the PBD algorithm and print the result.

    Args:
        matrix: A square SageMath matrix.
        show_plots: If True, matrix plots are shown.
        save_plots: If True, matrix plots are saved as PNG files.
        output_prefix: File name prefix for saved plots.

    The function prints the final result and does not return a value.
    This prevents SageMath from printing the same result twice when PBD(A)
    is called as the last command in a worksheet or script.
    """
    import time
    start_time = time.time()

    print("\nInitial matrix:", flush=True)
    show(matrix)

    if show_plots:
        show_blocks_with_lines(matrix, line_width=4)

    if save_plots:
        show_blocks_with_lines(
            matrix,
            line_width=4,
            output_file=output_prefix + "_initial.png",
        )

    transformed_matrix, row_order_zero_based, column_order_zero_based = transform_matrix_pbd(
        matrix,
        make_copy=True,
    )

    row_order = [index + 1 for index in row_order_zero_based]
    column_order = [index + 1 for index in column_order_zero_based]

    row_permutation_matrix = build_row_permutation_matrix(row_order_zero_based)
    column_permutation_matrix = build_column_permutation_matrix(column_order_zero_based)

    end_time = time.time()
    
    print("\nTransformed matrix:", flush=True)
    show(transformed_matrix)

    if show_plots:
        show_blocks_with_lines(transformed_matrix, line_width=3)

    if save_plots:
        show_blocks_with_lines(
            transformed_matrix,
            line_width=3,
            output_file=output_prefix + "_transformed.png",
        )

    print("\nFinal row order:", row_order)
    print("Final column order:", column_order)

    print("\nRow permutation matrix:", flush=True)
    show(row_permutation_matrix)

    print("\nColumn permutation matrix:", flush=True)
    show(column_permutation_matrix)

    print("\nProcessing time:", round(end_time - start_time, 6), "seconds")

    return None
