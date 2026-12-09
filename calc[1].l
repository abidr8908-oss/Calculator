%{
#include <cstdlib>
#include <cstring>
#include "calc.tab.hpp"
void yyerror(const char *s);
%}
%option noyywrap

NUM  ([0-9]+\.?[0-9]*|\.[0-9]+)([eE][+-]?[0-9]+)?

%%
[ \t\r]+                         ;
{NUM}                            { yylval.num = atof(yytext); return NUMBER; }
"deg"                            { return DEG; }
"rad"                            { return RAD; }
[a-zA-Z_][a-zA-Z0-9_]*/[ \t]*"(" { yylval.str = strdup(yytext); return FUNC; }
[a-zA-Z_][a-zA-Z0-9_]*           { yylval.str = strdup(yytext); return ID; }
\n                               { return EOL; }
.                                { return yytext[0]; }
%%
