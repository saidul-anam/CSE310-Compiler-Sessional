%option noyywrap
%x STRING
%x SINGLE_LINE_COMMENT
%x MULTI_LINE_COMMENT
%{
    #include<bits/stdc++.h>
    #include "2105156_lex.h"
    using namespace std;
    ofstream tokenout;
    SymbolTable symboltable(7);
    string str;
    int linecnt=1,errorcnt=0,strStartLine;
%}

DIGIT [0-9]

LETTER [a-zA-Z_]

EXPONENT [E][+-]?{DIGIT}+

NEWLINE (\r)?\n

CONST_INT [0-9]+

CONST_FLOAT {DIGIT}*(\.{DIGIT}+)?{EXPONENT}?

CONST_CHAR \'[^\\\'\n\r]\'

CONST_ESCAPE_CHAR \'\\[nt\\'afrbv0]\'

IDENTIFIER {LETTER}+[a-zA-Z0-9_]*
WHITESPACE [ \t\r]+
TOO_MANY_DEMICAL_POINTS_ERROR {DIGIT}*(\.{DIGIT}*)+(\.{DIGIT}*)+{EXPONENT}?
ILL_FORMAT_NUMBER_ERROR {DIGIT}*[Ee][+-]?{DIGIT}*(\.{DIGIT}*)+
INVALID_SUFFIX_OR_PREFIX_ERROR  {CONST_FLOAT}+{IDENTIFIER}+
MULTI_CHAR_CONST_ERROR \'.[^\'\r\n]+\' 
UNTERMINATED_CHAR_ERROR \'(.|\\\')?[^\'\r\n]*


%%
[\t\v]+ {}
{WHITESPACE} {}
{NEWLINE} {
    linecnt++;
}
if {addKeyword(tokenout,linecnt,"if","IF");}
else {addKeyword(tokenout,linecnt,"else","ELSE");}
for {addKeyword(tokenout,linecnt,"for","FOR");}
while {addKeyword(tokenout,linecnt,"while","WHILE");}
do {addKeyword(tokenout,linecnt,"do","DO");}
break {addKeyword(tokenout,linecnt,"break","BREAK");}
int {addKeyword(tokenout,linecnt,"int","INT");}
char {addKeyword(tokenout,linecnt,"char","CHAR");}
float {addKeyword(tokenout,linecnt,"float","FLOAT");}
double {addKeyword(tokenout,linecnt,"double","DOUBLE");}
void {addKeyword(tokenout,linecnt,"void","VOID");}
return {addKeyword(tokenout,linecnt,"return","RETURN");}
switch {addKeyword(tokenout,linecnt,"switch","SWITCH");}
default {addKeyword(tokenout,linecnt,"default","DEFAULT");}
case {addKeyword(tokenout,linecnt,"case","CASE");}
continue {addKeyword(tokenout,linecnt,"continue","CONTINUE");}
goto {addKeyword(tokenout,linecnt,"goto","GOTO");}
long {addKeyword(tokenout,linecnt,"long","LONG");}
short {addKeyword(tokenout,linecnt,"short","SHORT");}
static {addKeyword(tokenout,linecnt,"static","STATIC");}
unsigned {addKeyword(tokenout,linecnt,"unsigned","UNSIGNED");}

{CONST_INT} {
    addConstNumber(tokenout,linecnt,"CONST_INT",yytext);
}

{CONST_FLOAT} {
    addConstNumber(tokenout,linecnt,"CONST_FLOAT",yytext);
}
{CONST_CHAR} {
    addConstChar(tokenout,linecnt,yytext,"CONST_CHAR");
}
{CONST_ESCAPE_CHAR} {
     addConstEscapeChar(tokenout,linecnt,yytext,"CONST_CHAR");
}


[+-] {addOperator(tokenout,linecnt,yytext,"ADDOP");}
[*/%] {addOperator(tokenout,linecnt,yytext,"MULOP");}
"++"|"--" {addOperator(tokenout,linecnt,yytext,"INCOP");}
\<|"<="|>|">="|"=="|"!=" {addOperator(tokenout,linecnt,yytext,"RELOP");}
\= {addOperator(tokenout,linecnt,yytext,"ASSIGNOP");}
"&&"|"||" {addOperator(tokenout,linecnt,yytext,"LOGICOP");}
\! {addOperator(tokenout,linecnt,yytext,"NOT");}
\( {addPunctuator(tokenout,linecnt,yytext,"LPAREN");}
\) {addPunctuator(tokenout,linecnt,yytext,"RPAREN");}
\{ {addPunctuator(tokenout,linecnt,yytext,"LCURL");
     symboltable.enter_Scope();
}

\} {addPunctuator(tokenout,linecnt,yytext,"RCURL");
   symboltable.exit_Scope();
}
\[ {addPunctuator(tokenout,linecnt,yytext, "LTHIRD");}
\] {addPunctuator(tokenout,linecnt,yytext, "RTHIRD");}
\, {addPunctuator(tokenout,linecnt,yytext, "COMMA");}
\; {addPunctuator(tokenout,linecnt,yytext, "SEMICOLON");}


{IDENTIFIER} {addId(tokenout,linecnt,yytext,"ID");}

\" {str=yytext;
   strStartLine=linecnt;
   BEGIN STRING;
 }


<STRING>\\{NEWLINE} {
    str += yytext;
    linecnt++;
}
<STRING>\\\" {
    str+=yytext;
}
<STRING>[^\"\n\r] {
    str+=yytext;
}
<STRING>\" {
    str+=yytext;
    addString(tokenout,linecnt,str,"STRING");
    BEGIN INITIAL;
}

<STRING>{NEWLINE} {
    ERROR(strStartLine,str,"Unterminated string");
    errorcnt++;
    linecnt++;
    BEGIN INITIAL;
}

"//" {
    str=yytext;
    strStartLine=linecnt;
    BEGIN SINGLE_LINE_COMMENT;

}

<SINGLE_LINE_COMMENT>. {
    str+=yytext;
}
<SINGLE_LINE_COMMENT>\\{NEWLINE} {
    str+=yytext;
    linecnt++;
}
<SINGLE_LINE_COMMENT>{NEWLINE} {
    addComment(linecnt,str);
    linecnt++;
    BEGIN INITIAL;
}
"/*" {
    str = yytext;
    strStartLine = linecnt; 
    BEGIN MULTI_LINE_COMMENT;
}
<MULTI_LINE_COMMENT>. {
    str+=yytext;
}


<MULTI_LINE_COMMENT>{NEWLINE} {
    str += yytext;
    linecnt++;
}


<MULTI_LINE_COMMENT>"*/" {
    str += yytext;
    addComment(linecnt,str);
    BEGIN INITIAL;
} 
<MULTI_LINE_COMMENT><<EOF>> {
    
    ERROR(strStartLine,str,"Unterminated comment");
    errorcnt++;
    symboltable.printAllScopeTable();
    cout<<"Total lines: "<<linecnt<<endl;
    cout<<"Total errors: "<<errorcnt<<endl;
    return 0;
}

{TOO_MANY_DEMICAL_POINTS_ERROR} {
    ERROR(linecnt,yytext, "Too many decimal points");
    errorcnt++;
    cout<<endl;
}
{ILL_FORMAT_NUMBER_ERROR} {
    ERROR(linecnt,yytext, "Ill formed number");
    errorcnt++;
    cout<<endl;
}
{INVALID_SUFFIX_OR_PREFIX_ERROR} {
    ERROR(linecnt, yytext, "Invalid prefix on ID or invalid suffix on Number");
    errorcnt++;
}
{MULTI_CHAR_CONST_ERROR} {
    ERROR(linecnt, yytext, "Multi character constant error");
    errorcnt++;
    cout<<endl;
}
\'\' {
    ERROR(linecnt, yytext, "Empty character constant error");
    errorcnt++;
    cout<<endl;
}
{UNTERMINATED_CHAR_ERROR} {
    ERROR(linecnt, yytext, "Unterminated character");
    errorcnt++;
    cout<<endl;
}

<<EOF>> {
    symboltable.printAllScopeTable();
    cout<<"Total lines: "<<linecnt<<endl;
    cout<<"Total errors: "<<errorcnt<<endl;
    return 0;
}
. {
    ERROR(linecnt, yytext, "Unrecognized character");
    errorcnt++;
    }

%%
int main(int argc,char *argv[]){
    if(argc != 2){
        return 0;
    }
    FILE *fin = freopen(argv[1], "r", stdin);
    if(fin == nullptr){
        cout<<"Can't open the file."<<endl;
        return 0;
    }
    tokenout.open("2105156_token.txt");
    freopen("2105156_log.txt", "w", stdout);
    yyin = fin;
    yylex();
    fclose(yyin);
    return 0;
}