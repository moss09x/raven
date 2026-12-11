#include <stdio.h>
#include <stdlib.h>

void __echo(char *text) {
    fputs(text, stdout);
    fputs("\n", stdout);
}

void __exit(int code) {
    exit(code);
}
