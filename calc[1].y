%{
#include <cstdio>
#include <cstdlib>
#include <cmath>
#include <map>
#include <string>
using namespace std;

int yylex();
void yyerror(const char *s);

map<string,double> vars = {{"pi", M_PI}, {"e", M_E}, {"ans", 0}};
bool degMode = false;

double toRad(double x)   { return degMode ? x * M_PI / 180.0 : x; }
double fromRad(double x) { return degMode ? x * 180.0 / M_PI : x; }

double fact(double n, bool &ok) {
    if (n < 0 || n != floor(n) || n > 170) { ok = false; return 0; }
    double r = 1; for (int i = 2; i <= (int)n; i++) r *= i; return r;
}

double call1(const string &f, double x, bool &ok) {
    if (f=="sin")  return sin(toRad(x));
    if (f=="cos")  return cos(toRad(x));
    if (f=="tan")  return tan(toRad(x));
    if (f=="asin") return fromRad(asin(x));
    if (f=="acos") return fromRad(acos(x));
    if (f=="atan") return fromRad(atan(x));
    if (f=="sinh") return sinh(x);
    if (f=="cosh") return cosh(x);
    if (f=="tanh") return tanh(x);
    if (f=="sqrt") { if (x<0) { ok=false; return 0; } return sqrt(x); }
    if (f=="cbrt") return cbrt(x);
    if (f=="exp")  return exp(x);
    if (f=="ln")   { if (x<=0) { ok=false; return 0; } return log(x); }
    if (f=="log")  { if (x<=0) { ok=false; return 0; } return log10(x); }
    if (f=="log2") { if (x<=0) { ok=false; return 0; } return log2(x); }
    if (f=="abs")  return fabs(x);
    if (f=="floor")return floor(x);
    if (f=="ceil") return ceil(x);
    if (f=="round")return round(x);
    if (f=="fact") return fact(x, ok);
    fprintf(stderr, "Error: unknown function '%s'\n", f.c_str());
    ok = false; return 0;
}

double call2(const string &f, double a, double b, bool &ok) {
    if (f=="pow")   return pow(a, b);
    if (f=="atan2") return fromRad(atan2(a, b));
    if (f=="max")   return a > b ? a : b;
    if (f=="min")   return a < b ? a : b;
    if (f=="mod")   { if (b==0) { ok=false; return 0; } return fmod(a, b); }
    if (f=="logb")  { if (a<=0||b<=0||b==1) { ok=false; return 0; } return log(a)/log(b); }
    fprintf(stderr, "Error: unknown function '%s'\n", f.c_str());
    ok = false; return 0;
}
%}

%union { double num; char *str; }

%token <num> NUMBER
%token <str> FUNC ID
%token EOL DEG RAD
%type  <num> expr

%left  '+' '-'
%left  '*' '/' '%'
%right UMINUS
%right '^'
%left  '!'

%%
input : /* empty */
      | input line
      ;

line  : EOL
      | DEG EOL            { degMode = true;  puts("Mode: degrees"); }
      | RAD EOL            { degMode = false; puts("Mode: radians"); }
      | expr EOL           { vars["ans"] = $1; printf("= %.10g\n", $1); }
      | ID '=' expr EOL    { vars[$1] = $3; printf("%s = %.10g\n", $1, $3); free($1); }
      | error EOL          { yyerrok; }
      ;

expr  : NUMBER             { $$ = $1; }
      | ID                 { if (!vars.count($1)) { fprintf(stderr,"Error: undefined variable '%s'\n",$1); free($1); YYERROR; }
                             $$ = vars[$1]; free($1); }
      | expr '+' expr      { $$ = $1 + $3; }
      | expr '-' expr      { $$ = $1 - $3; }
      | expr '*' expr      { $$ = $1 * $3; }
      | expr '/' expr      { if ($3 == 0) { yyerror("division by zero"); YYERROR; } $$ = $1 / $3; }
      | expr '%' expr      { if ($3 == 0) { yyerror("modulo by zero"); YYERROR; } $$ = fmod($1, $3); }
      | expr '^' expr      { $$ = pow($1, $3); }
      | expr '!'           { bool ok = true; $$ = fact($1, ok); if (!ok) { yyerror("invalid factorial"); YYERROR; } }
      | '-' expr %prec UMINUS { $$ = -$2; }
      | '(' expr ')'       { $$ = $2; }
      | FUNC '(' expr ')'  { bool ok = true; $$ = call1($1, $3, ok); free($1);
                             if (!ok) { yyerror("math error"); YYERROR; } }
      | FUNC '(' expr ',' expr ')' { bool ok = true; $$ = call2($1, $3, $5, ok); free($1);
                             if (!ok) { yyerror("math error"); YYERROR; } }
      ;
%%

void yyerror(const char *s) { fprintf(stderr, "Error: %s\n", s); }

int main() {
    puts("Scientific Calculator (type 'deg' / 'rad' to switch mode, Ctrl+D to exit)");
    return yyparse();
}
