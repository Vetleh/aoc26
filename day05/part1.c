// BENCHMARK: skip
#include "../utilities/file_utils.h"
#include <assert.h>
#include <ctype.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum Operations { APPEND, MULTIPLY, DIVIDE, SWAP, OCTAL, BACKSPACE };

int decimalToOctal(int n) {
    int octal[sizeof(n) * CHAR_BIT];
    int curr_idx = 0;
    int local_n = n;

    while (local_n > 0) {
        octal[curr_idx++] = local_n % 8;
        local_n /= 8;
    }
    int result = 0;
    while (curr_idx > 0) {
        result = result * 10 + octal[--curr_idx];
    }
    return result;
}

char *replace_char(char *str, char find, char replace) {
    char *current_pos = strchr(str, find);
    while (current_pos) {
        *current_pos = replace;
        current_pos = strchr(current_pos + 1, find);
    }
    return str;
}

int execute_op(int op, int num, int op_num, int op_num_swap) {
    int displayNumb = num;
    switch (op) {
    case APPEND:
        for (int digits = op_num; digits >= 10; digits /= 10)
            displayNumb *= 10;
        displayNumb = displayNumb * 10 + op_num;
        break;
    case MULTIPLY:
        displayNumb = displayNumb * op_num;
        break;
    case DIVIDE:
        displayNumb = displayNumb / op_num;
        break;
    case SWAP: {
        char str[32];
        snprintf(str, sizeof str, "%d", displayNumb);
        replace_char(str, '0' + op_num, '0' + op_num_swap);
        displayNumb = atoi(str);
        break;
    }
    case OCTAL:
        displayNumb = decimalToOctal(displayNumb);
        break;
    case BACKSPACE:
        displayNumb /= 10;
        break;
    }
    return displayNumb;
}

// Do not add duplicates to the total sum
static void add_unique(int value, int seen[], size_t *count, int *sum) {
    for (size_t i = 0; i < *count; i++) {
        if (seen[i] == value)
            return;
    }
    seen[(*count)++] = value;
    *sum += value;
}

int main(int argc, char **argv) {
    const char *path = argc > 1 ? argv[1] : "day05/input.txt";
    size_t size = 0;
    char *input = read_text_file(path, &size);

    // Count amount of ops
    size_t capacity = 1;
    for (size_t i = 0; i < size; i++) {
        if (input[i] == ']') {

            capacity++;
        }
    }

    int (*matrix)[3] = calloc(capacity, sizeof *matrix);

    size_t counter = 0;
    size_t matrix_idx = 0;

    // Go through ops and add them to ops matrix
    while (counter < size) {
        if (input[counter] == ']') {
            matrix_idx++;
        } else if (input[counter] == 'b') {
            matrix[matrix_idx][0] = BACKSPACE;
            counter += 3;
        } else if (input[counter] == 'o') {
            matrix[matrix_idx][0] = OCTAL;
            counter += 2;
        } else if (input[counter] == '*' || input[counter] == '/') {
            matrix[matrix_idx][0] = input[counter] == '*' ? MULTIPLY : DIVIDE;
            char *end;
            matrix[matrix_idx][1] = (int)strtol(&input[counter + 1], &end, 10);
            counter = (size_t)(end - input) - 1;
        } else if (isdigit((unsigned char)input[counter])) {
            char *end;
            matrix[matrix_idx][1] = (int)strtol(&input[counter], &end, 10);
            if (strncmp(end, "->", 2) == 0) {
                matrix[matrix_idx][0] = SWAP;
                matrix[matrix_idx][2] = (int)strtol(end + 2, &end, 10);
            } else {
                matrix[matrix_idx][0] = APPEND;
            }
            counter = (size_t)(end - input) - 1;
        }

        counter++;
    }

    free(input);

    // Iterate over ops, make sure we do not double count
    int tot_sum = 0;
    size_t op_length = matrix_idx;
    capacity = 1;
    for (int depth = 0; depth < 3; depth++) {
        capacity = 1 + op_length * capacity;
    }

    int *seen = malloc(capacity * sizeof *seen);
    seen[0] = 0;
    size_t seen_count = 1;

    for (size_t i = 0; i < op_length; i++) {
        int after_i = execute_op(matrix[i][0], 0, matrix[i][1], matrix[i][2]);
        add_unique(after_i, seen, &seen_count, &tot_sum);
        for (size_t j = 0; j < op_length; j++) {
            int after_j =
                execute_op(matrix[j][0], after_i, matrix[j][1], matrix[j][2]);
            add_unique(after_j, seen, &seen_count, &tot_sum);
            for (size_t k = 0; k < op_length; k++) {
                int displayNumb = execute_op(matrix[k][0], after_j,
                                             matrix[k][1], matrix[k][2]);
                add_unique(displayNumb, seen, &seen_count, &tot_sum);
            }
        }
    }
    free(seen);
    free(matrix);
    assert(tot_sum == 17952);
    return 1;
}
