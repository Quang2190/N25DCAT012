#include <iostream>
#include <string>
#include <iomanip>

using namespace std;


const int BFR = 2;          
const int MAX_BLOCKS = 20;  
const int NUM_BUCKETS = 5; 

struct BookRecord {
    int bookID;
    string title;
    bool isEmpty;
    BookRecord() : bookID(-1), title(""), isEmpty(true) {}
};


struct DiskBlock {
    BookRecord records[BFR];
    int count;
    DiskBlock* overflowBlock; 
    DiskBlock() : count(0), overflowBlock(nullptr) {}
};

struct HeapFile {
    DiskBlock blocks[MAX_BLOCKS];
    int totalBlocksUsed = 1;

    void insert(int id, const string& title) {
        if (blocks[totalBlocksUsed - 1].count == BFR) {
            if (totalBlocksUsed >= MAX_BLOCKS) return;
            totalBlocksUsed++;
        }
        DiskBlock& target = blocks[totalBlocksUsed - 1];
        target.records[target.count].bookID = id;
        target.records[target.count].title = title;
        target.records[target.count].isEmpty = false;
        target.count++;
    }

    int searchLinear(int id, bool& found) {
        int blockAccesses = 0;
        found = false;
        for (int b = 0; b < totalBlocksUsed; b++) {
            blockAccesses++; // Moi lan doc 1 Block tinh la 1 Disk I/O
            for (int r = 0; r < blocks[b].count; r++) {
                if (blocks[b].records[r].bookID == id) {
                    found = true;
                    return blockAccesses;
                }
            }
        }
        return blockAccesses;
    }

    void displayBlocks() {
        cout << "\n=== 1. CAU TRUC BLOCK TRONG HEAP / SORTED FILE (BFR = " << BFR << ") ===\n";
        for (int b = 0; b < totalBlocksUsed; b++) {
            cout << "Block [" << b << "]: [ ";
            for (int r = 0; r < blocks[b].count; r++) {
                cout << blocks[b].records[r].bookID << " ";
            }
            cout << "]\n";
        }
    }
};


int searchBinarySortedFile(HeapFile& sortedFile, int id, bool& found) {
    int left = 0, right = sortedFile.totalBlocksUsed - 1;
    int blockAccesses = 0;
    found = false;

    while (left <= right) {
        int mid = left + (right - left) / 2;
        blockAccesses++; // Doc Block o giua len RAM (Buffer)

        DiskBlock& b = sortedFile.blocks[mid];
        int firstKey = b.records[0].bookID;
        int lastKey = b.records[b.count - 1].bookID;

        if (id >= firstKey && id <= lastKey) {
            for (int r = 0; r < b.count; r++) {
                if (b.records[r].bookID == id) {
                    found = true;
                    return blockAccesses;
                }
            }
            break;
        } else if (id < firstKey) {
            right = mid - 1;
        } else {
            left = mid + 1;
        }
    }
    return blockAccesses;
}


struct StaticHashFile {
    DiskBlock buckets[NUM_BUCKETS];

    ~StaticHashFile() {
        for (int i = 0; i < NUM_BUCKETS; i++) {
            DiskBlock* curr = buckets[i].overflowBlock;
            while (curr != nullptr) {
                DiskBlock* next = curr->overflowBlock;
                delete curr;
                curr = next;
            }
        }
    }

    int hashFunc(int key) {
        return key % NUM_BUCKETS; // Ham bam h(K) = K mod 5
    }

    void insert(int id, const string& title) {
        int bIdx = hashFunc(id);
        DiskBlock* curr = &buckets[bIdx];

        // Neu Bucket chinh da day (dung do/Collision), di toi Block vung tran
        while (curr->count == BFR) {
            if (curr->overflowBlock == nullptr) {
                curr->overflowBlock = new DiskBlock();
            }
            curr = curr->overflowBlock;
        }
        curr->records[curr->count].bookID = id;
        curr->records[curr->count].title = title;
        curr->records[curr->count].isEmpty = false;
        curr->count++;
    }

    int searchHash(int id, bool& found) {
        int blockAccesses = 0;
        found = false;
        int bIdx = hashFunc(id);
        DiskBlock* curr = &buckets[bIdx];

        while (curr != nullptr) {
            blockAccesses++; // Doc Bucket chinh hoac Overflow Block
            for (int r = 0; r < curr->count; r++) {
                if (curr->records[r].bookID == id) {
                    found = true;
                    return blockAccesses;
                }
            }
            curr = curr->overflowBlock;
        }
        return blockAccesses;
    }

    void displayBuckets() {
        cout << "\n=== 2. CAU TRUC BUCKET TRONG STATIC HASHING (h(K) = K mod " << NUM_BUCKETS << ") ===\n";
        for (int i = 0; i < NUM_BUCKETS; i++) {
            cout << "Bucket [" << i << "]: ";
            DiskBlock* curr = &buckets[i];
            while (curr != nullptr) {
                cout << "[ ";
                for (int r = 0; r < curr->count; r++) {
                    cout << curr->records[r].bookID << " ";
                }
                cout << "] ";
                if (curr->overflowBlock != nullptr) cout << "--> (Overflow) ";
                curr = curr->overflowBlock;
            }
            cout << "\n";
        }
    }
};

void runComparison(HeapFile& file, StaticHashFile& hashFile, int targetID, const string& note) {
    bool f1 = false, f2 = false, f3 = false;
    int ioHeap = file.searchLinear(targetID, f1);
    int ioSorted = searchBinarySortedFile(file, targetID, f2);
    int ioHash = hashFile.searchHash(targetID, f3);

    cout << "\n----------------------------------------------------------------------\n";
    cout << "TIM MA SACH: " << targetID << " (" << note << ") -> Trang thai: "
         << (f1 ? "TIM THAY" : "KHONG TON TAI") << "\n";
    cout << "  1. Heap File (Linear Search)   : Ton " << ioHeap << " Block I/O\n";
    cout << "  2. Sorted File (Binary Search) : Ton " << ioSorted << " Block I/O\n";
    cout << "  3. Static Hashing (h(K)=K%5)   : Ton " << ioHash << " Block I/O\n";
}

int main() {
    HeapFile file;
    StaticHashFile hashFile;


    int sampleIDs[12] = {101, 105, 110, 112, 115, 120, 125, 130, 135, 140, 145, 150};

    for (int i = 0; i < 12; i++) {
        string title = "Sach_" + to_string(sampleIDs[i]);
        file.insert(sampleIDs[i], title);
        hashFile.insert(sampleIDs[i], title);
    }

 
    file.displayBlocks();
    hashFile.displayBuckets();

 
    runComparison(file, hashFile, 112, "Bucket khong bi tran - Ly tuong");
    runComparison(file, hashFile, 150, "Bucket 0 bi tran nhieu lan");
    int customID;
    while (true) {
        cout << "\nNhap ma sach bat ky de test (nhap 0 de thoat): ";
        if (!(cin >> customID) || customID == 0) break;
        runComparison(file, hashFile, customID, "Kiem tra truc tiep");
    }

    return 0;
}