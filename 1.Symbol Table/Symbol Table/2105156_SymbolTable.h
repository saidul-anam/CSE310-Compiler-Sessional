#include<bits/stdc++.h>
#include "2105156_ScopeTable.h"
using namespace std;

class SymbolTable{
   
    ScopeTable *currentScopeTable;
    int scopeTableSize;
    public:
    SymbolTable(int scopeTableSize){
        this->scopeTableSize=scopeTableSize;
        currentScopeTable=new ScopeTable(scopeTableSize,nullptr);
    }
    ~SymbolTable(){
        ScopeTable *temp=currentScopeTable;
        while(temp!=nullptr){
            currentScopeTable=currentScopeTable->getParent();
            delete temp;
            temp=currentScopeTable;
        }
    }
   void enter_Scope(ostream& output){
    currentScopeTable=new ScopeTable(scopeTableSize,currentScopeTable);
   output<<"\tScopeTable# "<<currentScopeTable->getId()<<" created"<<endl;
   }
   ScopeTable *getCurrentScopeTable(){
    return currentScopeTable;
   }
   void exit_Scope(ostream& output){
    if(currentScopeTable==nullptr){
        return;
    }
    ScopeTable *temp=currentScopeTable;
    output<<"\tScopeTable# "<<currentScopeTable->getId()<<" removed"<<endl;
    currentScopeTable=currentScopeTable->getParent();
    delete temp;
}

bool insert(string name,string type,ostream& output){
    if(currentScopeTable==nullptr){
        currentScopeTable=new ScopeTable(scopeTableSize,nullptr);

    }
 return currentScopeTable->Insert(name,type,output);
}

bool remove(string name,ostream& output){
    if(currentScopeTable==nullptr){

        return false;
    }
    else{
        return currentScopeTable->Delete(name,output);
    }
}

SymbolInfo *lookup(string name,ostream& output){
    if(currentScopeTable==nullptr){
        return nullptr;
    }
    SymbolInfo *symbolInfo=currentScopeTable->Lookup(name,output);
    if(symbolInfo==nullptr){
     //maybe it's not in this scopetable 
     //let's go to parent
     ScopeTable *temp=currentScopeTable->getParent();
     while(temp!=nullptr){
        symbolInfo=temp->Lookup(name,output);
        if(symbolInfo!=nullptr){
            break;
        }
        temp=temp->getParent();
     }
    }
    if(symbolInfo==nullptr){
        output<<"\t'"<<name<<"' not found in any of the ScopeTables"<<endl;
    }
    return symbolInfo;
}
void printCurrentScopeTable(ostream& output){
    if(currentScopeTable==nullptr){
        return;
    }
    currentScopeTable->print(1,output);
}

void printAllScopeTable(ostream& output){
    ScopeTable *temp=currentScopeTable;
    int tab=1;
    while(temp!=nullptr){
        temp->print(tab,output);
        temp=temp->getParent();
        tab++;
    }
}
int gethitCount(){
    int x=0;
    ScopeTable *temp=currentScopeTable;
    while(temp!=nullptr){
        x+=temp->getHitCount();
        temp=temp->getParent();
    }
    return x;
}
int getCurrentHitCount(){
    return currentScopeTable->getHitCount();
}
};