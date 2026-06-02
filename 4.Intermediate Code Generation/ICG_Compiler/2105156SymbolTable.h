
#include <iostream>
#include <fstream>
#include <string>
#include <map>
#include <vector>
#pragma once
using namespace std;
    extern std::ofstream parserLogFile;
class SymbolInfo{
public:
string name;
string type;
SymbolInfo *next;
bool isArr;
bool isFunction;
int arraySize;
string vartype;
int offset;
int paramCount=2;
bool isParam=false;
void setParam(bool isParam){
    this->isParam=isParam;
}
bool getParams(){
    return isParam;}
void setParamCount(int count){
    this->paramCount=this->paramCount+count;
}
int getParamCount(){
    return this->paramCount;
}
bool isGlobal=false;
void setGlobal(bool isGlobal){
    this->isGlobal=isGlobal;
}
bool getGlobal(){
    return isGlobal;
}
vector<string>paramList;
SymbolInfo(string name,string type,string vartype,bool isArray=false,int arraySize=0){
    this->name=name;
    this->type=type;
    this->next=nullptr;
    this->isArr=isArray;
    this->arraySize=arraySize;
    this->vartype=vartype;
    this->isFunction=false;
}
SymbolInfo(SymbolInfo &other){
    this->name=other.name;
    this->type=other.type;
    this->next=other.next;
    this->arraySize=other.arraySize;
    this->isArr=other.isArr;
    this->vartype=other.vartype;
}
void setOffset(int offset){
    this->offset=offset;
}
int getOffset(){
    return offset;  }

string getName(){
    return name;
}
void setisFunc(bool fun){
    this->isFunction=fun;
}
bool getFunc(){
    return this->isFunction;
}
void paramInsert(vector<string>func){
    this->paramList=func;
}
vector<string>getParam(){
    return paramList;
}
string getVarType(){
    return vartype;
}
string getType(){
    return type;
}
bool isArray(){
    return isArr;
}
int getArraySize(){
    return arraySize;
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
  void setIsArray(bool isArr){
        this->isArr = isArr;
    }
    
    void setArraySize(int arraySize){
        this->arraySize = arraySize;
    }


};
class ScopeTable{
    int variable;
    SymbolInfo **table;
    ScopeTable *parent;
    int tableSize;
    string id;
    int childCount;
    int hitCount;
    int calcHash(string key){
        return SDBMHash(key,tableSize)%tableSize;
    }
    //# 1 hash function
    unsigned int SDBMHash ( string str , unsigned int num_buckets ) {
        unsigned int hash = 0;
         unsigned int len = str . length () ;
        
         for ( unsigned int i = 0; i < len ; i ++)
         {
         hash = (( str [ i ]) + ( hash << 6) + ( hash << 16) - hash ) ;
         }
        
     return hash%num_buckets ;
         }
   //# 2  hash function
         unsigned int APHash(string str, unsigned int num_buckets) {
            unsigned long hash = 0;
            for (size_t i = 0; i < str.length(); i++) {
                char c = str[i];
                if ((i & 1) == 0) {
                    hash ^= ((hash << 7) ^ c ^ (hash >> 3));
                } else {
                    hash ^= (~((hash << 11) ^ c ^ (hash >> 5)));
                }
                hash %= num_buckets;
            }
            return hash;
        }
        
  //# 3 hash function
  
  unsigned int RSHash(string str, unsigned int num_buckets) {
    unsigned int b = 378551;
    unsigned int a = 63689;
    unsigned long hash = 0;

    for (char c : str) {
        hash = hash * a + c;
        a = a * b;
        hash %= num_buckets;
    }

    return hash;
}
//# 4 hash function
unsigned int BKDRHash(string str, unsigned int num_buckets) {
    unsigned int seed = 1313;
    unsigned long hash = 0;
    for (char c : str) {
        hash = (hash * seed + c) % num_buckets;
    }
    return hash;
}unsigned int DJB2Hash(string str, unsigned int num_buckets) {
    unsigned long hash = 5381;
    for (char c : str) {
        hash = ((hash << 5) + hash) + c;
    }
    return hash%num_buckets;
}



public:
ScopeTable(int n,ScopeTable *parent){
    childCount=0;
    tableSize=n;
    hitCount=0;
    table=new SymbolInfo*[tableSize];
    for(int i=0;i<tableSize;i++){
        table[i]=nullptr;
    }
    this->parent=parent;
    id="";
    if(parent!=nullptr){
        variable++;
        parent->childCount++;
         id=parent->id+"."+to_string(parent->childCount);
    }
    else{
        id="1";
        variable=1;
    }

}

~ScopeTable(){
    for(int i=0;i<tableSize;i++){
        if(table[i]!=nullptr){
            SymbolInfo *temp=table[i];
            while(temp!=nullptr){
                SymbolInfo *curr=temp;
                temp=temp->next;
                delete curr;}}}
    delete [] table;

            }

            ScopeTable *getParent(){
                return parent;
            }
    
  string getId(){
    return id;
  }
        bool Insert(string name,string type,string vartype,bool isArray=false,int arraySize=0){

            int id=calcHash(name);
            if(table[id]==nullptr){
                table[id]=new SymbolInfo(name,type,vartype,isArray,arraySize);
                return true;
            }
        SymbolInfo *current=table[id];
        SymbolInfo *prev=nullptr;
        int pos=0;
        if(current!=nullptr){
            this->hitCount++;
        }
        while(current!=nullptr){
            if(current->name==name){
                this->hitCount=this->hitCount-1;
                cout<<"< "<<name<< " : "<<type<<" >" <<" already exists in ScopeTable# "<<this->getId()<<" at position "<<id<<", "<<pos<<endl<<endl;
          return false;
        }
        pos++;
        prev=current;
        current=current->next;
        }
        prev->setNext(new SymbolInfo(name,type,vartype,isArray,arraySize));
        return true;}


        SymbolInfo *Lookup(string name){
            int id=calcHash(name);
            SymbolInfo *current=table[id];
            int pos=0;
            while(current!=nullptr){
                if(current->name==name){
                     cout<<"'"<<name<<"' found in ScopeTable# "<<this->getId()<<" at position "<<id+1<<", "<<pos+1<<endl;
                return current;
                }
                pos++;
                current=current->getNext();
            }
            return nullptr;
        }
        bool Delete(string name){
        int id=calcHash(name);
        SymbolInfo *current=table[id];
        SymbolInfo *prev=nullptr;
        int pos=0;
        while(current!=nullptr){
            if(current->name==name){
               if(prev==nullptr){
                table[id]=current->getNext();
               }
               else{
                prev->setNext(current->getNext());
               }
               delete current;
               cout<<"\tDeleted '"<<name<<"' from ScopeTable# "<<this->getId()<<" at position "<<id+1<<", "<<pos+1<<endl;
               return true;
            }
            pos++;
            prev=current;
            current=current->getNext();
        }
        cout<<"\tNot found in the current ScopeTable"<<endl;
      return false;
        }

        void print(int tab){
            string s="";
            for(int i=0;i<tab;i++){
             s+="\t";
            }
         parserLogFile<<"ScopeTable # "<<this->getId()<<endl;
            for(int i=0;i<tableSize;i++){
                 SymbolInfo *temp=table[i];
                 int k=0;
                 if(temp!=nullptr) {parserLogFile<<i<<" --> ";
                    k=1;}
                 while(temp!=nullptr){
                  parserLogFile<<"< "<<temp->getName()<<" : "<<temp->getType()<<" >";
                  temp=temp->getNext();
                 }
               if(k==1){parserLogFile<<endl;}
            }
        }
        int getHitCount(){
            return hitCount;
        }

};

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
   void enter_Scope(){
    currentScopeTable=new ScopeTable(scopeTableSize,currentScopeTable);
   }
   ScopeTable *getCurrentScopeTable(){
    return currentScopeTable;
   }
   void exit_Scope(){
    if(currentScopeTable==nullptr){
        return;
    }
    ScopeTable *temp=currentScopeTable;
    currentScopeTable=currentScopeTable->getParent();
    delete temp;
}

bool insert(string name,string type,string vartype){
    if(currentScopeTable==nullptr){
        currentScopeTable=new ScopeTable(scopeTableSize,nullptr);

    }
 return currentScopeTable->Insert(name,type,vartype,false,0);
}
bool insertArray(string name,string type,string vartype,int arraySize){
         if(currentScopeTable==nullptr){
            currentScopeTable=new ScopeTable(scopeTableSize,nullptr);
        }
        return currentScopeTable->Insert(name, type,vartype, true, arraySize);
}

bool remove(string name){
    if(currentScopeTable==nullptr){

        return false;
    }
    else{
        return currentScopeTable->Delete(name);
    }
}

SymbolInfo *lookup(string name){
    if(currentScopeTable==nullptr){
        return nullptr;
    }
    SymbolInfo *symbolInfo=currentScopeTable->Lookup(name);
    if(symbolInfo==nullptr){
     //maybe it's not in this scopetable 
     //let's go to parent
     ScopeTable *temp=currentScopeTable->getParent();
     while(temp!=nullptr){
        symbolInfo=temp->Lookup(name);
        if(symbolInfo!=nullptr){
            break;
        }
        temp=temp->getParent();
     }
    }
    if(symbolInfo==nullptr){
        cout<<"\t'"<<name<<"' not found in any of the ScopeTables"<<endl;
    }
    return symbolInfo;
}
bool lookUp(string name){
    if(currentScopeTable==nullptr){
            return false;
        }
        SymbolInfo *symbolInfo=currentScopeTable->Lookup(name);
        if(symbolInfo==nullptr){
            ScopeTable *temp=currentScopeTable->getParent();
            while(temp!=nullptr){
                symbolInfo=temp->Lookup(name);
                if(symbolInfo!=nullptr){
                    break;
                }
                temp=temp->getParent();
            }
        }
        return (symbolInfo != nullptr);
}
bool lookUpsameScope(string name){
    if(currentScopeTable==nullptr){
            return false;
        }
        SymbolInfo *symbolInfo=currentScopeTable->Lookup(name);
        return (symbolInfo!=nullptr);
}
   SymbolInfo* getVariableInfo(string name){
        if(currentScopeTable==nullptr){
            return nullptr;
        }
        SymbolInfo *symbolInfo=currentScopeTable->Lookup(name);
        if(symbolInfo==nullptr){
            ScopeTable *temp=currentScopeTable->getParent();
            while(temp!=nullptr){
                symbolInfo=temp->Lookup(name);
                if(symbolInfo!=nullptr){
                    break;
                }
                temp=temp->getParent();
            }
        }
        return symbolInfo;
    }
void printCurrentScopeTable(){
    if(currentScopeTable==nullptr){
        return;
    }
    currentScopeTable->print(1);
}

void printAllScopeTable(){
    ScopeTable *temp=currentScopeTable;
    int tab=1;
    while(temp!=nullptr){
        temp->print(tab);
        temp=temp->getParent();
        tab++;
    }
    parserLogFile<<endl;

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