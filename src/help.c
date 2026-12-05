#include <stdio.h>
#include <string.h>
#include "help.h"

int printHelp(int argc, char **argv, int options[OPT_COUNT]) {

    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "-t") == 0 ||
            strcmp(argv[i], "--tree") == 0) {
            options[OPT_TREE] = 1;
        }
        else if (strcmp(argv[i], "-d") == 0 ||
                 strcmp(argv[i], "--debug") == 0) {
            options[OPT_DEBUG] = 1;
        }
        else if (strcmp(argv[i], "-h") == 0 ||
                 strcmp(argv[i], "--help") == 0) {
            options[OPT_HELP] = 1;
        }
        else {
            fprintf(stderr, "Option inconnue : %s\n", argv[i]);
            return 1;
        }
    }

    if (options[OPT_HELP]) {
        printf("Usage: %s [OPTIONS]\n", argv[0]);
        printf("Options:\n");
        printf("  -t, --tree     affiche l'arbre abstrait\n");
        printf("  -d, --debug    active le mode debug\n");
        printf("  -h, --help     affiche cette aide\n");
    }

    return 0;
}