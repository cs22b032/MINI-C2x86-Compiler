%{
    #include <bits/stdc++.h>
    #include "lex.yy.a4.h"
    using namespace std;
    void yyerror(string);
    int yylex(void);
    //Global Variables
    bool isNumber(string s) {
        return !s.empty() && std::all_of(s.begin(), s.end(), ::isdigit);
    }
    string file_name = "";
    map<int, list<string>> next_line;
    map<int, set<string>> USE;
    map<int, string> DEF;
    map<int, set<string>> IN;
    map<int, set<string>> OUT;
    map<int, list<int>> parents;
    vector<bool> isNotLive;
    map<string, int> label_line;
    int line_no = 1;
    ofstream ofile;
    #define cout ofile

    void debug2() {
        cout << "___________Parents________\n";
        for(auto it: parents) {
            cout << "[" << it.first << "] <- ";
            for(auto t: it.second) {
                cout << t << " ";
            } 
            cout << endl;
        }        
        cout << "________IN____________\n";
        for(auto it: IN) {
            cout << "IN[" << it.first << "] : ";
            for(auto t: it.second) {
                cout << t << " ";
            } 
            cout << endl;
        }
        cout << "________OUT____________\n";
        for(auto it: OUT) {
            cout << "OUT[" << it.first << "] : ";
            for(auto t: it.second) {
                cout << t << " ";
            } 
            cout << endl;
        }
    }

    void debug1() {
        // cout << "________USE____________\n";
        // for(auto it: USE) {
        //     cout << "USE[" << it.first << "] : ";
        //     for(auto t: it.second) {
        //         cout << t << " ";
        //     } 
        //     cout << endl;
        // }
        // cout << "________DEF____________\n";
        // for(auto it: DEF) {
        //     cout << "DEF[" << it.first << "] : ";
        //      cout << it.second << " ";
        //     cout << endl;
        // }
        // // cout << "____________line to label_________\n";
        // // for(auto it: label_line) {
        // //     cout << it.first << " " << it.second << endl;
        // // }
        // // cout << line_no -1 << endl;
        // cout << "___________Next line ____________\n";
        // for(auto it: next_line) {
        //     cout << "[" << it.first << "] -> ";
        //     for(auto t: it.second) {
        //         cout << t << " ";
        //     } 
        //     cout << endl;
        // }
    }

    // void calculateInOut() {
    //     line_no--;
    //     next_line[line_no].clear();
    //     updateParents();
    //     IN.clear();
    //     OUT.clear();
    //     OUT[line_no] = {};

    //     bool changed = true;
    //     while (changed) {
    //         changed = false;

    //         for (int node = line_no; node >= 1; node--) {
    //             set<string> newOUT;
    //             for (auto elem : next_line[node]) {
    //                 int target = isNumber(elem) ? stoi(elem) : label_line[elem];
    //                 newOUT.insert(IN[target].begin(), IN[target].end());
    //             }
    //             if (OUT[node] != newOUT) {
    //                 OUT[node] = newOUT;
    //                 changed = true;
    //             }
    //             set<string> newIN = USE[node];
    //             set<string> tempOUT = OUT[node];
    //             tempOUT.erase(DEF[node]);  
    //             newIN.insert(tempOUT.begin(), tempOUT.end());

    //             if (IN[node] != newIN) {
    //                 IN[node] = newIN;
    //                 changed = true;
    //             }
    //         }
    //     }
    //     // debug2();
    // }


    list<int> getNextLine(int num) {
        list<int> nline;
        for(auto e: next_line[num]) {
            if(isNumber(e)) nline.push_back(stoi(e));
            else nline.push_back(label_line[e]);
        }
        return nline;
    }

    string line_to_label(int line) {
        for(auto l: label_line) {
            if(l.second == line) return l.first;
        }
        return to_string(line);
    }

    void updateParents() {
        parents.clear();
        for(int i = 1; i <= line_no; i++) {
            for(auto elem: next_line[i]) {
                if(isNumber(elem)) {
                    int num = stoi(elem);
                    parents[num].push_back(i);
                }
                else {
                    parents[label_line[elem]].push_back(i);
                }
            }
        }
    }

    void calculateInOut() {
        line_no--;
        next_line[line_no].clear();
        updateParents();
        IN.clear();
        OUT.clear();
        OUT[line_no] = {};

        bool changed = true;
        while (changed) {
            changed = false;

            for (int node = line_no; node >= 1; node--) {
                set<string> newOUT;
                for (auto elem : next_line[node]) {
                    int target = isNumber(elem) ? stoi(elem) : label_line[elem];
                    newOUT.insert(IN[target].begin(), IN[target].end());
                }
                if (OUT[node] != newOUT) {
                    OUT[node] = newOUT;
                    changed = true;
                }
                set<string> newIN = USE[node];
                set<string> tempOUT = OUT[node];
                tempOUT.erase(DEF[node]);  
                newIN.insert(tempOUT.begin(), tempOUT.end());

                if (IN[node] != newIN) {
                    IN[node] = newIN;
                    changed = true;
                }
            }
        }
        // debug2();
    }


    // void optimizeTAC() {
    //     line_no--;
    //     isNotLive.resize(line_no + 1, false);
    //     bool isNotChanged = false;
    //     next_line[line_no].clear();
    //     // debug1(); 
    //     updateParents();
    //     calculateInOut();

    //     while(!isNotChanged) {
    //         isNotChanged = true;
    //         for(int i = 1; i < line_no; i++) {
    //             // debug1();
    //             if(DEF.find(i) != DEF.end() && DEF[i] != "") {
    //                 if(OUT[i].find(DEF[i]) == OUT[i].end() && !OUT.empty()) { 
    //                     if (!isNotLive[i]) {
    //                         // cout << "Removing line " << i << endl;
    //                         isNotLive[i] = true;
    //                         isNotChanged = false;
    //                         for(auto prnt : parents[i]) {
    //                             next_line[prnt].remove(line_to_label(i));
    //                             next_line[prnt].insert(next_line[prnt].end(), next_line[i].begin(), next_line[i].end());
    //                         }
    //                     }
    //                 }
    //             }
    //         }
    //         updateParents();
    //         calculateInOut();
    //     }
    // }
%}

%union {
    int ival;
    char* sval;
}
%token IF GOTO PRINT EQEQ NEQ LT LEQ GT GEQ 
%token<sval> ID 
%token<ival> INTEGER_LITERAL 
%%

program: tacProgram {calculateInOut();} Queries;

tacProgram:
    TACLine tacProgram
    |   ;

TACLine:
    AssignmentStatement                 {line_no++; next_line[line_no-1].push_back(to_string(line_no)); }
    | UnaryAssignmentStatement                 {line_no++; next_line[line_no-1].push_back(to_string(line_no)); }
    | ConditionalJump                 {line_no++; next_line[line_no-1].push_back(to_string(line_no)); }
    | UnconditionalJump                 {line_no++; }
    | LabelDefinition                 {line_no++; next_line[line_no-1].push_back(to_string(line_no)); }
    | IOStatement                 {line_no++; next_line[line_no-1].push_back(to_string(line_no)); }
    ;

AssignmentStatement: 
    ID '=' Expression       {DEF[line_no] = $1;}
    ;

Expression:
    ID Operator ID          {USE[line_no].insert($1); USE[line_no].insert($3);}
    | ID Operator INTEGER_LITERAL           {USE[line_no].insert($1);}
    | INTEGER_LITERAL Operator ID           {USE[line_no].insert($3);}
    | INTEGER_LITERAL Operator INTEGER_LITERAL          
    | ID                                    {USE[line_no].insert($1);}
    | INTEGER_LITERAL
    ;

Operator: '+' | '-' | '*' | '/';

UnaryAssignmentStatement:
    ID '=' UnaryOperator ID     {DEF[line_no] = $1; USE[line_no].insert($4);}
    ;

UnaryOperator:
    '-' 
    | '!'
    ;

ConditionalJump:
    IF ID ComparisonOperator ID GOTO ID         {USE[line_no].insert($2); USE[line_no].insert($4);next_line[line_no].push_back($6);}
    ;

ComparisonOperator: 
    EQEQ
    | NEQ 
    | LT 
    | LEQ 
    | GT 
    | GEQ
    ;

UnconditionalJump:
    GOTO ID         {next_line[line_no].push_back($2);}
    ;

LabelDefinition:
    ID ':' {label_line[$1] = line_no;}
    ;

IOStatement: 
    PRINT ID   {USE[line_no].insert($2);}
    ;

Queries:
    Queries INTEGER_LITERAL {
            if(OUT[$2].empty()) cout << " " << endl; 
            else {
                    for(auto item: OUT[$2]) {
                    cout << item << " ";
                }
                cout << endl;
            }
    }
    |
    ;

%%

void yyerror(string c) {
    cerr << c << endl;
    exit(1);
}
void lex_parse(const string &file1, const string &file2){
    ifstream infile1(file1), infile2(file2);
    if(!infile1.is_open() || !infile2.is_open()){
        cerr << "Error opening file." << endl;
        return;
    }
    ostringstream content;
    content << infile1.rdbuf() << "\n";
    content << infile2.rdbuf();
    string combined_content = content.str();
    YY_BUFFER_STATE buffer = yy_scan_string(combined_content.c_str());
    yyparse();
    yy_delete_buffer(buffer);
}

int main(int argc, char* argv[]){
    string outfile = argv[1];
    for(int i = outfile.size() -1; i >=0 ; i--) {
        if(outfile[i] == '/') break;
        else file_name.push_back(outfile[i]);
    }
    reverse(file_name.begin(), file_name.end());
    // cout << file_name << endl;
    ofile.open(file_name);
    lex_parse(argv[1],argv[2]);
    ofile.close();
    return 0;
}