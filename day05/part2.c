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
static int add_unique(int value, int seen[], size_t *count, long long *sum) {
    for (size_t i = 0; i < *count; i++) {
        if (seen[i] == value)
            return 0;
    }
    seen[(*count)++] = value;
    *sum += value;
    return 1;
}

static void check_op_sum(int (*matrix)[3], int size, int *seen,
                         size_t *seen_count, long long *tot_sum,
                         int display_num) {
    for (int i = 0; i < size; i++) {
        int new_display_num =
            execute_op(matrix[i][0], display_num, matrix[i][1], matrix[i][2]);
        if (new_display_num > 9999) {
            continue;
        }
        if (new_display_num == 0) {
            continue;
        }
        if (add_unique(new_display_num, seen, seen_count, tot_sum)) {
            check_op_sum(matrix, size, seen, seen_count, tot_sum,
                         new_display_num);
        }
    }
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
    long long tot_sum = 0;
    size_t op_length = matrix_idx;

    int *seen = malloc(10000 * sizeof *seen);
    seen[0] = 0;
    size_t seen_count = 1;
    int display_num = 0;

    check_op_sum(matrix, op_length, seen, &seen_count, &tot_sum, display_num);

    free(seen);
    free(matrix);
    assert(tot_sum == 41269647);
    return 0;
}
