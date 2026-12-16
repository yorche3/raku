unit module EfficientSort;

class RedBlackNode is export(:TEST) {
    has Int $.key;
    has Int $.count = 1;
    has Bool $.is-red = True;
    has RedBlackNode $.left;
    has RedBlackNode $.right;
}

class RBTree is export(:TEST) {
    has RedBlackNode $!root;
}

sub quick-sort(Mu $arr --> Mu) is export {
    Nil;
}

sub merge-sort(Mu $arr --> Mu) is export {
    Nil;
}

sub heap-sort(Mu $arr --> Mu) is export {
    Nil;
}

sub red-black-tree-sort(Mu $arr --> Mu) is export {
    Nil;
}

sub heap-build(Mu $arr --> Mu) is export(:TEST) {
    Nil;
}

sub sift-down(Mu $arr, Int:D $n, Int:D $root --> Mu) is export(:TEST) {
    Nil;
}

sub rb-empty(--> Mu) is export(:TEST) {
    Nil;
}

sub rb-insert(RBTree:D $tree, Int:D $value --> Mu) is export(:TEST) {
    Nil;
}

sub rb-to-sequence(RBTree:D $tree --> Mu) is export(:TEST) {
    Nil;
}

sub rb-root(RBTree:D $tree --> Mu) is export(:TEST) {
    Nil;
}
