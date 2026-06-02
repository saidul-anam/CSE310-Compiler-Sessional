#include<bits/stdc++.h>
#include "2105156_SymbolTable.h"
using namespace std;
int ScopeTable::variable = 0;
string processString(string type){
    string output = "";
    int i = 0;
    int n = type.length();
    
    while (i < n && type[i] != ' ') {
        output += type[i];
        i++;
    }
    if(output=="STRUCT"||output=="UNION"){
    while (i < n && type[i] == ' ') i++;
    output += ",{";
    while (i < n) {
        string t = "", v = "";
        while (i < n && type[i] != ' ') {
            t += type[i];
            i++;
        }
        while (i < n && type[i] == ' ') i++;
        while (i < n && type[i] != ' ') {
            v += type[i];
            i++;
        }
        output += "(" + t + "," + v + ")";
        while (i < n && type[i] == ' ') i++;
        if (i < n) output += ",";
    }

    output += "}";}
    else if(output=="FUNCTION"){
        while (i < n && type[i] == ' ') i++;
        output += ",";
        string t="";
        while (i < n&& type[i]!=' ') {
          t+=type[i];
          i++;
        }
        output+=t+"<==(";
        i++;
        t="";
        while(i<n){
          if(type[i]!=' '){
            t+=type[i];
          }
          else{
            output+=t+",";
            t="";
          }
          i++;  
        }
   output+=t+")";
        }
    else{
        output="";
        output=type;
    }
    return output;
    }


int main(int argc,char *argv[])
{
    if(argc !=3){
        return 1;
    }
    ifstream input_file(argv[1]);
    ofstream output(argv[2]);
    if(!input_file){
        return 1;
    }
 int n,hitcount=0,entry=0,scopeCount=1;
 input_file>>n;
 SymbolTable symbolTable(n);
 output<<"\tScopeTable# 1 created"<<endl;
 string line;
 getline(input_file,line);
 int cnt=0;
 while(getline(input_file,line)){
    cnt++;
    output<<"Cmd "<<cnt<<": "<<line<<endl;
    istringstream iss(line);
    string cmd;
    iss>>cmd;
    if(cmd=="Q"){
        ScopeTable *table=symbolTable.getCurrentScopeTable();
        hitcount+=symbolTable.gethitCount();
        while(table!=nullptr){
            symbolTable.exit_Scope(output);
            table=symbolTable.getCurrentScopeTable();
        }
        break;
    }
    else if(cmd=="I"){
     string name,rest,type;
     iss>>name;
     getline(iss, rest);
        if (!rest.empty() && rest[0] == ' ') {
            rest = rest.substr(1);
        }
    type=processString(rest);
    if(symbolTable.insert(name,type,output)){
        entry++;
    }
    else{

    }
    }
    else if(cmd =="L"){
     string name;
     iss>>name;
     string rest;
     getline(iss,rest);
     if(!rest.empty()){
      output<<"\tNumber of parameters mismatch for the command L"<<endl;
     }
     else {
        SymbolInfo *symbolInfo=symbolTable.lookup(name,output);
     }
    }
    else if(cmd=="D"){
    string name;
    iss>>name;
    if(name==""){
        output<<"\tNumber of parameters mismatch for the command D"<<endl;
    }
    else if(symbolTable.remove(name,output)){
       }
        else{
        }

    }
    else if(cmd=="P"){
    char a;
    if(iss>>a){
        if(a=='C'){
            symbolTable.printCurrentScopeTable(output);
        }
        else if(a=='A'){
            symbolTable.printAllScopeTable(output);
        }
    }
    }
    else if(cmd=="S"){
        scopeCount++;
     symbolTable.enter_Scope(output);
    }
    else if(cmd=="E"){
        hitcount+=symbolTable.getCurrentHitCount();
        symbolTable.exit_Scope(output);
    }
    else{
        output<<"  Invalid command"<<endl;
    }

 }
 cout<<"number of collision: "<<hitcount<<endl;
 float ans=float(hitcount)/float(n*scopeCount);
cout<<"Perchantage : "<<ans<<endl;
}