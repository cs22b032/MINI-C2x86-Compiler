%{
   #include <stdio.h>
   #include "y.tab.h"
   #include <string.h>
   #include <stdlib.h>
   #include <iostream>
   #include <cstring>
   #include <string>
   using namespace std;
   void yyerror(string);
   void printToken(char * u){
    //   cout << "Lex : " << u << endl;
   }

%}
%option noyywrap
%option header-file="lex.yy.a4.h"
%%
\:                      {return *yytext;}
\=                      {return *yytext;}
"print"                 {return PRINT;}
"if"                    {return IF;}
"goto"                  {return GOTO;}
"=="                    {return EQEQ;}
"!="                    {return NEQ;}
"<"                     {return LT;}
"<="                    {return LEQ;}
">"                     {return GT;}
">="                    {return GEQ;}
"+"                     {return *yytext; }
"-"                     {return *yytext; }
"*"                     {return *yytext; }
"/"                     {return *yytext; }
"!"                     {return *yytext; }
[0-9]+                  {yylval.ival = stoi(yytext); return INTEGER_LITERAL;}
[a-zA-Z][a-zA-Z0-9]*    {yylval.sval = strdup(yytext); return ID;}
[ \n\t\r]               {}
.                       {yyerror("syntax error");}
%%            