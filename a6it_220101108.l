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
    printf("\n          SYMBOL TABLE          \n");
    printf("%-25s %-20s\n", "TOKEN", "CLASSIFICATION");
    printf("--------------------------------------------------\n");
    
    for (int idx = 0; idx < counter; idx++) {
        printf("%-25s %-20s\n", symTab[idx].identifier, symTab[idx].classification);
    }
    printf("=================================\n");
}

#define RESERVED_WORD 101
#define NAME_TOKEN 102
#define INTEGER_VALUE 103
#define FLOAT_VALUE 104
#define CHARACTER_VALUE 105
#define TEXT_VALUE 106
#define OPERATOR_SYMBOL 107
#define INLINE_COMMENT 108
#define BLOCK_COMMENT 109
#define UNRECOGNIZED 110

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

"begin"|"end"|"if"|"else"|"while"|"do"|"for"|"return"|"void"|"char"|"integer"|"float"|"bool"|"const" {return RESERVED_WORD;}

[a-zA-Z_][a-zA-Z0-9_]* {return NAME_TOKEN;}

{SIGN}?([1-9][0-9]*|0) {return INTEGER_VALUE;}

{DECIMAL_PART}{EXPONENT_PART}?|{NUM_SEQUENCE}{EXPONENT_PART} {return FLOAT_VALUE;}

'{CHAR_SEQUENCE}' {return CHARACTER_VALUE;}

\"{STR_SEQUENCE}?\" {return TEXT_VALUE;}

"["|"]"|"("|")"|"->"|"++"|"--"|"&"|"*"|"+"|"-"|"!"|"/"|"%"|"<<"|">>"|"<"|">"|"<="|">="|"=="|"!="|"^"|"|"|"&&"|"||"|"?"|":"|";"|"="|"," {return OPERATOR_SYMBOL;}

"//"[^\n]* {return INLINE_COMMENT;}

"/*"([^*]|"*"+[^*/])*"*"+"/" {return BLOCK_COMMENT;}

{WHITESPACE}|{NEWLINE} { /* Skip whitespace */ }

. {return UNRECOGNIZED;}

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
    
    int token_code;
    while ((token_code = yylex())) {
        switch (token_code) {
            case RESERVED_WORD:
                printf("<RESERVED_WORD, %s>\n", yytext);
                break;
                
            case NAME_TOKEN:
                printf("<NAME_TOKEN, %s>\n", yytext);
                register_entry(yytext, "IDENTIFIER");
                break;
                
            case INTEGER_VALUE:
                printf("<INTEGER_VALUE, %s>\n", yytext);
                register_entry(yytext, "INT_VALUE");
                break;
                
            case FLOAT_VALUE:
                printf("<FLOAT_VALUE, %s>\n", yytext);
                register_entry(yytext, "FLOAT_VALUE");
                break;
                
            case CHARACTER_VALUE:
                printf("<CHARACTER_VALUE, %s>\n", yytext);
                register_entry(yytext, "CHAR_VALUE");
                break;
                
            case TEXT_VALUE:
                printf("<TEXT_VALUE, %s>\n", yytext);
                register_entry(yytext, "STRING_VALUE");
                break;
                
            case OPERATOR_SYMBOL:
                printf("<OPERATOR_SYMBOL, %s>\n", yytext);
                break;
                
            case INLINE_COMMENT:
                printf("<INLINE_COMMENT>\n");
                break;
                
            case BLOCK_COMMENT:
                printf("<BLOCK_COMMENT>\n");
                break;
                
            case UNRECOGNIZED:
                printf("<UNRECOGNIZED, %s>\n", yytext);
                break;
                
            default:
                printf("<UNKNOWN_TOKEN, %s>\n", yytext);
                break;
        }
    }

    // Display the lookup registry after analysis
    display_symTab();
    
    if (argc > 1) {
        fclose(yyin);
    }
    
    return 0;
}