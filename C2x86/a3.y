%{
    #include <bits/stdc++.h>
    #include <stdio.h>
    #include <stdlib.h>
    #include <string.h>
    #include "tac.tab.h"
    #include <ctype.h>
    using namespace std;

    void yyerror(const char *s);
    int yylex();
    int yywrap();
    struct symbolStruct {
        string dataType;
        string dataSize;
        symbolStruct() : dataType(""), dataSize("") {}
        symbolStruct(string a, string b): dataType(a), dataSize(b) {};
    };
    void debug(int i){
        cout << "** " << i <<" **" << endl;
    }

    void printStruct(symbolStruct s){
        cout << s.dataType << " " << s.dataSize << endl;
    }

    struct bssStruct {
        string dataType;
        string size;

        bssStruct() {};
        bssStruct(string dt, string size) : dataType(dt), size(size) {};
    };
    extern bool isbackSlash;
    map <string, bssStruct> bssSection;                             // name , struct
    map <string, string> dataSection;                               //tempName, quotedString

    void printBss(){
        cout << "\t.bss\n";
        for(auto item: bssSection){
            cout << item.first << ":\t.space " << item.second.size << endl;
        }
        cout << endl;
    }

    void printData(){
        cout << "\t.data\n";
        for(auto item: dataSection){
            cout << item.second << ":\t.asciz " << item.first << endl;
        }
    }

    void funPrologue(string funLabel) {
        string funName = funLabel;
        funName.pop_back();
        cout << "\t.globl "<< funName << "\n"<< funLabel <<"\n\tpushl\t%ebp\n\tmovl\t%esp, %ebp\n";
    }

    int dataValCount = 1;
    int topOffset = 4;
    int bottomOffset = 0;
    map <string, string> varMap;                                                           //variable_name -> mapped index on stack
    bool useLeal = false;
    string tempSpace(string t){
        if(varMap.find(t) == varMap.end()){
            bottomOffset -= 4;
            cout << "\tsubl\t$" << 4 << ", %esp\n";
            varMap[t] = to_string(bottomOffset) + "(%ebp)";
        }
        return varMap[t];
    }
    string getVarSpace(string v){
        if(varMap.find(v) != varMap.end()) return varMap[v];
        else return v;
    }

    char* idtext;
    char* id1text;

    int argCount = 0;
    string tempConv;
    set<string> isString;
    void assignInst(string a, string b) {
        if(a == b) return;
        if(a[0] == '%' || b[0] == '%') {
            cout << "\tmovl\t" << b << ", " << a << "\n";
            return;
        }
        if(b != "%eax")
            cout << "\tmovl\t" << b << ", " << "%eax\n";
        cout << "\tmovl\t%eax" << ", " << a << "\n";
    }
    bool isArithExp = false;
    set<string> paramList;

%}

%union {
    int ival;
    char* str;
}

%token           IF '(' ')' '[' ']' RETVAL RETURN CALL GOTO GLOBAL 
%token<str>      PARAM LABEL_NAME LABEL_DECL FUN_LABEL QUOTED_STRING TEMP_REG EQEQ NEQ LEQ GEQ LT GT VAR INT STRING QUOTED_CHAR 
%token<str>      ADD SUB MUL DIV 
%token<ival>     POSNUM
%type <str>      datatype identifier boolOpt operator
%start code
%%
code:
    {cout << "\t.text\n";} program
    ;

program:
    function program
    | global_decl program
    |
    ;

function:
    FUN_LABEL {funPrologue($1);} lines RETURN
    {
        cout << "\tleave\n\tret\n" << endl; 
        topOffset = 4;
        bottomOffset = 0;
        varMap.clear();
        paramList.clear();
        isString.clear();
    }
    ;

parameter:
    VAR '=' PARAM 
    {
        topOffset += 4;
        varMap[$1] = to_string(topOffset) + "(%ebp)";
        paramList.insert($1);
    }
    ;
    

lines:
    lines line
    | line
    ;

line:
    functionCall                         //done
    | parameter                         //done
    | assignment                        //done
    | goto                                  //done
    | condJump                              //done
    | LABEL_DECL           {cout << $1 << endl;} //done
    | declaration                       //done
    | expression
    ;

functionCall:
    arguments CALL VAR 
    {
        cout << "\tcall\t" << $3 << endl;
        cout << "\taddl\t$" << argCount*4 <<", %esp\n";
        argCount = 0;
    }
    ;

arguments:
    PARAM '=' identifier arguments
    {
        cout << "\tpushl\t" << $3 << endl;
        argCount++;
    }
    | 
    ;

identifier:
    VAR                 {
                            if(paramList.find($1) != paramList.end()) {
                                useLeal = false;
                            }
                            else if(isString.find($1) != isString.end()) {
                                useLeal = true;
                            }
                            string temp = getVarSpace($1); 
                            $$ = strdup(temp.c_str());
                            idtext = strdup($$);
                        }
    | TEMP_REG          { 
                            string temp = tempSpace($1); 
                            $$ = strdup(temp.c_str()); 
                            idtext = strdup($$); 
                        }
    | QUOTED_STRING     { 
                            string temp;
                            if(dataSection.find($1) == dataSection.end()) {
                                dataSection[$1] = "str" + to_string(dataValCount++); 
                            }
                            temp = "$" + dataSection[$1]; 
                            $$ = strdup(temp.c_str()); 
                            idtext = strdup($$); 
                        }
    | POSNUM            { 
                            string temp = "$" + to_string($1); 
                            $$ = strdup(temp.c_str()); 
                            idtext = strdup($$); 
                        }
    | RETVAL            { 
                            string temp = "%eax"; 
                            $$ = strdup(temp.c_str()); 
                            idtext = strdup($$); 
                        }
    | SUB POSNUM        { 
                            string temp = "$-" + to_string($2); 
                            $$ = strdup(temp.c_str()); 
                            idtext = strdup($$); 
                        }
    | ADD POSNUM        { 
                            string temp = "$" + to_string($2); 
                            $$ = strdup(temp.c_str()); 
                            idtext = strdup($$); 
                        }
    ;


assignment:
    VAR '=' identifier              {assignInst(getVarSpace($1), $3);}
    | TEMP_REG '=' identifier       
    {
        if(useLeal) {
            cout << "\tleal\t" << $identifier << ", " << "%eax\n";
            assignInst(tempSpace($1), "%eax");
            useLeal = false;
        }
        else
        assignInst(tempSpace($1), $3);
    }
    | RETVAL '=' identifier         {assignInst("%eax", $3);}
    | TEMP_REG '=' QUOTED_CHAR       
    {
        if (isbackSlash) {
            cout << "\tmovb\t$" << 0 << ", %al\n";
            isbackSlash = false;
        }
        else        
            cout << "\tmovb\t$" << $3 << ", %al\n";
    }
    | VAR '[' identifier ']' '=' TEMP_REG          
    {
        isString.insert($1);
        cout << "\tmovl\t" << $3 << ", %ebx\n";
        //assuming it as local variable;
        string final_add;

        if(paramList.find($1) != paramList.end()){
            cout <<"\tmovl\t"<< varMap[$1] << ", %ecx\n";
            final_add = "(%ecx, %ebx, 1)";
        }
        else if(varMap.find($1) != varMap.end()) {
            final_add = varMap[$1];
            final_add.pop_back();
            final_add += ", %ebx, 1)";
        }
        else {
            final_add = string($1) + "(%ebx)";
        }
        cout << "\tmovb\t" << "%al, " << final_add << endl;
    }
    | TEMP_REG '=' VAR '[' identifier ']'           
    {
        cout << "\tmovl\t" << $5 << ", %ebx\n";
        //assuming it as local variable;
        string final_add;

        if(paramList.find($3) != paramList.end()){
            cout <<"\tmovl\t"<< varMap[$3] << ", %ecx\n";
            final_add = "(%ecx, %ebx, 1)";
        }
        else if(varMap.find($3) != varMap.end()) {
            final_add = varMap[$3];
            final_add.pop_back();
            final_add += ", %ebx, 1)";
        }
        else {
            final_add = string($3) + "(%ebx)";
        }
        cout << "\tmovb\t" << final_add << ", %al" << endl;
    }
    ;

expression:
    TEMP_REG  '=' binaryopt
    {
        if(isArithExp) assignInst(tempSpace($1), "%eax");
        isArithExp = false;
    }
    ;

binaryopt:
    identifier operator identifier
    {
        assignInst("%eax", $1);
        if(string($2) == "idivl") 
        {
            cout << "\tmovl\t" << $3 << ", %ebx" << "\n\tcdq\n\tidivl\t%ebx\n";
        }
        else
        cout << "\t" << $2 << "\t" << $3 << ", %eax\n";
        isArithExp = true;
    }
    | identifier boolOpt identifier 
    {
        // cout << $1 << " " << $3 << " " << $4 << endl; 
        cout << "\tmovl\t" << $1 << ", " << "%eax\n";
        cout << "\tcmpl\t" << $3 << ", " << "%eax\n";
        cout << "\t" << $2 << "\t" ;
    }
    ;


operator:
    ADD  {$$ = $1;}
    | SUB {$$ = $1;}
    | MUL {$$ = $1;}
    | DIV {$$ = $1;}
    ;

goto:
    GOTO LABEL_NAME 
    {
        cout << "\tjmp\t" << $2 << endl;
    }
    ;

condJump:
    IF '('TEMP_REG')' GOTO LABEL_NAME GOTO LABEL_NAME
    {
        cout << $8 << endl;
        cout << "\tjmp\t" << $6 << endl; 
    }
    ;

boolOpt:
    EQEQ    { $$ = $1;}
    | NEQ   { $$ = $1;}
    | LEQ   { $$ = $1;}
    | GEQ   { $$ = $1;}
    | LT    { $$ = $1;}
    | GT    { $$ = $1;}
    ;

global_decl:
    GLOBAL VAR datatype POSNUM 
    {
        bssStruct temp($datatype, to_string($POSNUM));
        bssSection[$2] = temp;
    }
    ;

declaration:
    VAR VAR datatype POSNUM 
    {
        int num = 0;
        if(string($3) == "int") num = 4;
        else if(string($3) == "string") {

            num = $4 ;
            if($4 % 4 != 0)
                num += (4 - $4%4);
        }
        bottomOffset -= num;
        varMap[$2] = to_string(bottomOffset) + "(%ebp)";
        cout << "\tsubl\t$" << num << ", %esp\n";
    }
    ;

datatype:
    INT         {$$ = $1;}
    | STRING    {$$ = $1;}
    ;
%%


void yyerror(const char* msg) {
    cerr << msg << endl;
    exit(1);
}

int main() {
    yyparse();
    printBss();
    printData();
    /* cout << "\t.section .note.GNU-stack,\"\",@progbits\n"; */
    return 0;
}