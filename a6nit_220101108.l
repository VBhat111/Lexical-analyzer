%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    char *identifier;
    char *classification; // Storing the token classification as string
} TableEntry;

TableEntry symTab[2000];
int counter = 0;

// Function to register a new entry to the lookup table
void register_entry(char *identifier, char *class_type) {
    // Verify if entry already exists in registry
    for (int idx = 0; idx < counter; idx++) {
        if (strcmp(symTab[idx].identifier, identifier) == 0) {
            return; // Entry already exists
        }
    }
    
    // Insert new entry if not found
    if (counter < 2000) {
        symTab[counter].identifier = strdup(identifier);
        symTab[counter].classification = strdup(class_type);
        counter++;
    } else {
        fprintf(stderr, "Error: Lookup registry capacity exceeded!\n");
    }
}

// Function to display the contents of lookup registry
void display_symTab() {
    printf("=================================\n");
    printf("\n         SYMBOL TABLE           \n");
    printf("%-25s %-20s\n", "TOKEN", "CLASSIFICATION");
    printf("--------------------------------------------------\n");
    
    for (int idx = 0; idx < counter; idx++) {
        printf("%-25s %-20s\n", symTab[idx].identifier, symTab[idx].classification);
    }
    printf("=================================\n");
}

%}

NUM_SEQUENCE [0-9]+
SIGN [+-]
DECIMAL_PART {NUM_SEQUENCE}?\.{NUM_SEQUENCE}|{NUM_SEQUENCE}\.
EXPONENT_PART [eE]{SIGN}?{NUM_SEQUENCE}

ESCAPE_SEQUENCE \\['"\?\\abfnrtv]

CHAR_ELEMENT [^'\\\n]|{ESCAPE_SEQUENCE}
CHAR_SEQUENCE {CHAR_ELEMENT}{CHAR_ELEMENT}*

STR_ELEMENT [^"\\\n]|{ESCAPE_SEQUENCE}
STR_SEQUENCE {STR_ELEMENT}{STR_ELEMENT}*

WHITESPACE      [ \t\r]+
NEWLINE       \n

%%

"begin"|"end"|"if"|"else"|"while"|"do"|"for"|"return"|"void"|"char"|"integer"|"float"|"bool"|"const" {
    printf("<RESERVED_WORD, %s>\n", yytext);
}

[a-zA-Z_][a-zA-Z0-9_]* {
    printf("<NAME_TOKEN, %s>\n", yytext);
    register_entry(yytext, "IDENTIFIER");
}

{SIGN}?([1-9][0-9]*|0) {
    printf("<INTEGER_VALUE, %s>\n", yytext);
    register_entry(yytext, "INT_VALUE");
}

{DECIMAL_PART}{EXPONENT_PART}?|{NUM_SEQUENCE}{EXPONENT_PART} {
    printf("<FLOAT_VALUE, %s>\n", yytext);
    register_entry(yytext, "FLOAT_VALUE");
}

'{CHAR_SEQUENCE}' {
    printf("<CHARACTER_VALUE, %s>\n", yytext);
    register_entry(yytext, "CHAR_VALUE");
}

\"{STR_SEQUENCE}?\" {
    printf("<TEXT_VALUE, %s>\n", yytext);
    register_entry(yytext, "STRING_VALUE");
}

"["|"]"|"("|")"|"->"|"++"|"--"|"&"|"*"|"+"|"-"|"!"|"/"|"%"|"<<"|">>"|"<"|">"|"<="|">="|"=="|"!="|"^"|"|"|"&&"|"||"|"?"|":"|";"|"="|"," {
    printf("<OPERATOR_SYMBOL, %s>\n", yytext);
}

"//"[^\n]* {
    printf("<INLINE_COMMENT>\n");
}

"/*"([^*]|"*"+[^*/])*"*"+"/" {
    printf("<BLOCK_COMMENT>\n");
}

{WHITESPACE}|{NEWLINE} { /* Skip whitespace */ }

. {
    printf("<UNRECOGNIZED, %s>\n", yytext);
}

%%

int yywrap() {
    return 1;
}

int main(int argc, char *argv[])
{
    if (argc > 1) {
        FILE *input_file = fopen(argv[1], "r");
        if (!input_file) {
            fprintf(stderr, "Error: Unable to open file %s\n", argv[1]);
            return 1;
        }
        yyin = input_file;
    }
    
    yylex();

    // Display the lookup registry after analysis
    display_symTab();
    
    if (argc > 1) {
        fclose(yyin);
    }
    
    return 0;
}