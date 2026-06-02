#include<bits/stdc++.h>
#include "2105156_SymbolInfo.h"
using namespace std;
class ScopeTable{
    static int variable;
    SymbolInfo **table;
    ScopeTable *parent;
    int tableSize;
    int id;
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
         hash = (( str [ i ]) + ( hash << 6) + ( hash << 16) - hash ) %
        num_buckets ;
         }
        
     return hash ;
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
    if(parent!=nullptr){
        variable++;
        parent->childCount++;
        id=variable;
    }
    else{
        id=1;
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
    
  int getId(){
    return id;
  }
        bool Insert(string name,string type,ostream& output){

            int id=calcHash(name);
            if(table[id]==nullptr){
                table[id]=new SymbolInfo(name,type);
                output<<"\tInserted in ScopeTable# "<<this->getId()<<" at position "<<id+1<<", 1"<<endl;
                return true;
            }
        SymbolInfo *current=table[id];
        SymbolInfo *prev=nullptr;
        int pos=1;
        if(current!=nullptr){
            this->hitCount++;
        }
        while(current!=nullptr){
            if(current->name==name){
                this->hitCount=this->hitCount-1;
            output<<"\t'"<<name<<"' already exists in the current ScopeTable"<<endl;
                return false;
        }
        pos++;
        prev=current;
        current=current->next;
        }
        prev->setNext(new SymbolInfo(name,type));
        output<<"\tInserted in ScopeTable# "<<this->getId()<<" at position "<<id+1<<", "<<pos<<endl;
        return true;}


        SymbolInfo *Lookup(string name,ostream& output){
            int id=calcHash(name);
            SymbolInfo *current=table[id];
            int pos=0;
            while(current!=nullptr){
                if(current->name==name){
                output<<"\t'"<<name<<"' found in ScopeTable# "<<this->getId()<<" at position "<<id+1<<", "<<pos+1<<endl;
                return current;
                }
                pos++;
                current=current->getNext();
            }
            return nullptr;
        }
        bool Delete(string name,ostream& output){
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
               output<<"\tDeleted '"<<name<<"' from ScopeTable# "<<this->getId()<<" at position "<<id+1<<", "<<pos+1<<endl;
               return true;
            }
            pos++;
            prev=current;
            current=current->getNext();
        }
        output<<"\tNot found in the current ScopeTable"<<endl;
      return false;
        }

        void print(int tab,ostream& output){
            string s="";
            for(int i=0;i<tab;i++){
             s+="\t";
            }
         output<<s<<"ScopeTable# "<<this->getId()<<endl;
            for(int i=0;i<tableSize;i++){
                 output<<s<<i+1<<"--> ";
                 SymbolInfo *temp=table[i];
                 while(temp!=nullptr){
                  output<<"<"<<temp->getName()<<","<<temp->getType()<<"> ";
                  temp=temp->getNext();
                 }
                 output<<endl;
            }
        }
        int getHitCount(){
            return hitCount;
        }

};
