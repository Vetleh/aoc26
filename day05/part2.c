// BENCHMARK: skip
#include "../utilities/file_utils.h"
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv)
{
    const char *path = argc > 1 ? argv[1] : "day05/input.txt";
    char *input = read_text_file(path, NULL);
    if (!input)
    {
        fprintf(stderr, "Could not read %s\n", path);
        return EXIT_FAILURE;
    }

    // TODO: Solve part 2 using input.
    free(input);

    fputs("Day 05, part 2 (not implemented)\n", stderr);
    return EXIT_FAILURE;
}