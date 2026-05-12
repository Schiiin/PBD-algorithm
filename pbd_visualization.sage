"""
Visualization tools for the block structure of a matrix.
"""


def find_blocks(matrix):
    """
    Find diagonal blocks of a matrix.

    A block (start, end) is detected when the lower-left submatrix below it
    contains only zeros.

    Args:
        matrix: A square SageMath matrix.

    Returns:
        A list of pairs (start, end) that describe block boundaries.
    """
    n_rows = matrix.nrows()
    blocks = []
    start = 0

    for end in range(n_rows):
        lower_left_submatrix = matrix[end + 1:n_rows, start:end + 1]

        if lower_left_submatrix.is_zero():
            blocks.append((start, end))
            start = end + 1

        if start >= n_rows:
            break

    return blocks


def show_blocks_with_lines(matrix, line_width=3, output_file=None, figsize=5):
    """
    Plot a matrix and highlight detected blocks with borders.

    Args:
        matrix: A square SageMath matrix.
        line_width: Border line width.
        output_file: Path for saving the image. If None, the plot is shown.
        figsize: Figure size for interactive output.

    Returns:
        A SageMath graphics object.
    """
    blocks = find_blocks(matrix)
    plot_object = matrix.plot(cmap="Greys")

    for start, end in blocks:
        left = start - 0.5
        right = end + 0.5
        top = start - 0.5
        bottom = end + 0.5

        plot_object += line([(left, top), (right, top)], thickness=line_width)
        plot_object += line([(left, bottom), (right, bottom)], thickness=line_width)
        plot_object += line([(left, top), (left, bottom)], thickness=line_width)
        plot_object += line([(right, top), (right, bottom)], thickness=line_width)

    if output_file is None:
        show(plot_object, figsize=figsize)
    else:
        plot_object.save(output_file)

    return plot_object
