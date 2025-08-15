%{
   #include <stdio.h>
   #include <bits/stdc++.h>
   #include "a3.tab.h"
   using namespace std;
   void yyerror(const char*);
   void printToken(char * u){
      // cout << "Lex: " << u << endl;
   }
   bool isbackSlash = false;

%}

literal     [a-zA-Z_][a-zA-Z0-9_]* 

%%
\+             {printToken(yytext); string temp = ("addl"); yylval.str =  strdup(temp.c_str()); return ADD;}
\-             {printToken(yytext); string temp = ("subl"); yylval.str =  strdup(temp.c_str()); return SUB;}
\*             {printToken(yytext); string temp = ("imull"); yylval.str =  strdup(temp.c_str()); return MUL;}
\/             {printToken(yytext); string temp = ("idivl"); yylval.str =  strdup(temp.c_str()); return DIV;}
=              {printToken(yytext); return *yytext;}
"=="           {printToken(yytext); string temp = ("jne"); yylval.str =  strdup(temp.c_str()); return EQEQ;}
\!\=           {printToken(yytext); string temp = ("je"); yylval.str =  strdup(temp.c_str());return NEQ;}
\<=            {printToken(yytext); string temp = ("jg"); yylval.str =  strdup(temp.c_str());return LEQ;}
\>=            {printToken(yytext); string temp = ("jl"); yylval.str =  strdup(temp.c_str());return GEQ;}
\<             {printToken(yytext); string temp = ("jge"); yylval.str =  strdup(temp.c_str());return LT;}
\>             {printToken(yytext); string temp = ("jle"); yylval.str =  strdup(temp.c_str());return GT;}
"if"           {printToken(yytext); return IF;}
"("            {printToken(yytext); return *yytext; }
")"            {printToken(yytext); return *yytext; }
"["            {printToken(yytext); return *yytext; }
"]"            {printToken(yytext); return *yytext; }
"retval"       {printToken(yytext); return RETVAL;}
"return"       {printToken(yytext); return RETURN;}
"call"         {printToken(yytext); return CALL;}
"goto"         {printToken(yytext); return GOTO;}
"global"       {printToken(yytext); return GLOBAL;}
"'\\0'"         {printToken(yytext); isbackSlash = true;yylval.str = strdup(yytext); return QUOTED_CHAR;}
\'([^\']|\\\'|\\0|\\\\|\\n)\'  {printToken(yytext); yylval.str = strdup(yytext); return QUOTED_CHAR;}
"int"          {printToken(yytext); yylval.str = strdup(yytext); return INT;}
"char"         {printToken(yytext); string temp = "string"; yylval.str = strdup(temp.c_str()); return STRING;}
"param"[0-9]+  {printToken(yytext); yylval.str = strdup(yytext); return PARAM;}
[t][0-9]+      {printToken(yytext); yylval.str = strdup(yytext); return TEMP_REG; }
[L][0-9]+      {printToken(yytext); yylval.str = strdup(yytext); return LABEL_NAME;}
[L][0-9]+\:    {printToken(yytext); yylval.str = strdup(yytext); return LABEL_DECL;}
{literal}      {printToken(yytext); yylval.str = strdup(yytext); return VAR;}
{literal}\:    {printToken(yytext); yylval.str = strdup(yytext); return FUN_LABEL;}
\"([^\"]|\\\")*\" {printToken(yytext); yylval.str = strdup(yytext); return QUOTED_STRING;}
[0-9]+                   {printToken(yytext); yylval.ival = stoi(yytext); return POSNUM; }
[ \n\t\r]      {}
.              {yyerror("syntax error");}
%%             

int yywrap(){
   return 1;
}