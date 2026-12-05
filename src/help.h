#ifndef HELP_H
#define HELP_H

enum {
    OPT_HELP,
    OPT_TREE,
    OPT_DEBUG,
    OPT_COUNT
};

int printHelp(int argc, char **argv, int * options);

#endif