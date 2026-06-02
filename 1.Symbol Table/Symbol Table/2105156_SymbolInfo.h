#include<bits/stdc++.h>
using namespace std;
class SymbolInfo{
public:
string name;
string type;
SymbolInfo *next;
SymbolInfo(string name,string type){
    this->name=name;
    this->type=type;
    this->next=nullptr;
}
SymbolInfo(SymbolInfo &other){
    this->name=other.name;
    this->type=other.type;
    this->next=other.next;
}
string getName(){
    return name;
}
string getType(){
    return type;
}
SymbolInfo * getNext(){
    return next;
}
void setName(string name){
    this->name=name;
}
void setType(string type){
    this->type=type;
}
void setNext(SymbolInfo* next){
    this->next=next;
}



};