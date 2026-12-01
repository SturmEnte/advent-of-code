#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../common/file_utils.h"

#define IDS_LENGTH 128

int compare(const void *a, const void *b) {
    const int *ra = (const int *)a;
    const int *rb = (const int *)b;
    if(ra[1] < rb[1]) return -1;
    return 1;
}

int main(int argc, char *argv[]) {

    // The first argument (excluding the execution) is the input file name
    char *my_file = argv[1];
    char *file_content = NULL;

    file_content = read_file_to_string(my_file);

    if (file_content == NULL) {
        printf("File empty");
        return -1;
    }

    printf("--- File Content ---\n%s\n--- End of File ---\n", file_content);
    
    char *delimiter = "\n";
    char *line = strtok(file_content, delimiter);

    int idsSkale = 1;

    // 0: ID, 1: occurrences
    int (*ids)[2] = malloc(IDS_LENGTH * idsSkale * sizeof *ids);
    if (ids == NULL) {
        printf("Failed to allocate memory!");
        return -2;
    }

    int length = 0;

    // Iterate through the instructions
    while (line != NULL) {

        int id = atoi(line);
    
        // Increment id occurance or add id if not in ids
        for(int i = 0; i <= length; i++) {
            
            // Add new entry
            if(i == length) {
                // Check if enough space is free in array
                // Reallocate if not
                if(length == IDS_LENGTH * idsSkale) {
                    idsSkale++;
                    int (*tmp)[2] = realloc(*ids, IDS_LENGTH * idsSkale * sizeof *ids);
                    if(tmp == NULL) {
                        printf("Failed to reallocate memory!");
                        free(ids);
                        return -2;
                    }
                    ids = tmp;
                }

                ids[length][0] = id;
                ids[length][1] = 1;
                length++;
                break;
            }

            // Increment id occurance
            if(ids[i][0] == id) {
                ids[i][1]++;
                break;
            }
        }

        line = strtok(NULL, delimiter);
    }

    // Sort IDs array by occurance
    qsort(ids, length, sizeof(*ids), compare);

    printf("The code is: %d", ids[0][0] * ids[1][0] * ids[2][0]);

    // Free the allocated memory
    free(file_content);
    free(ids);

    return 0;
}