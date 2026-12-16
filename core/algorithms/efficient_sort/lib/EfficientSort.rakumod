unit module EfficientSort;

# efficient_sort — ordenamientos eficientes (módulo 08).
#
# Especificación: 08_Efficient_Sort
#
# Contrato: recibe un Array de enteros o Nil (ausencia) y devuelve un Array
# ordenado de menor a mayor, o Nil si la entrada es ausencia. La secuencia vacía
# es una entrada presente y devuelve una secuencia vacía presente; no se lanza
# ninguna excepción para validar la entrada.
#
# Propiedad en Raku: los arrays son mutables y se pasan por referencia, así que
# quick-sort y heap-sort ordenan in-place el mismo Array que reciben y devuelven
# esa misma identidad (`===`); merge-sort y red-black-tree-sort devuelven un
# contenedor nuevo sin modificar la entrada.
#
# Costes: quick es Hoare con pivote central, O(n log n) promedio y O(n²) peor,
# con pila O(log n) al recurrir solo la partición menor; merge es O(n log n)
# estable con buffer auxiliar O(n); heap es O(n log n) con sift-down iterativo y
# construcción bottom-up O(n) sobre el array; el árbol rojo-negro LLRB 2-3
# guarda un contador por clave, construye en O(log(d + 1)) por inserción y emite
# en Θ(n).
#
# Superficie de prueba (Vía B): heap-build(arr) y sift-down(arr, n, root) con
# `root` 0-based, y las ayudas del árbol rb-empty, rb-insert, rb-to-sequence y
# rb-root, más los accessors de solo lectura de RedBlackNode y RBTree.

class RedBlackNode is export(:TEST) {
    has Int $.key;
    has Int $.count = 1;
    has Bool $.is-red = True;
    has RedBlackNode $.left;
    has RedBlackNode $.right;
}

class RBTree is export(:TEST) {
    has RedBlackNode $!root;

    # Raíz del árbol: un RedBlackNode o la ausencia (tipo indefinido).
    method root(--> Mu) {
        $!root;
    }

    method set-root($node) {
        $!root = $node;
    }
}

# ===== Quick Sort: Hoare con pivote central =====

# Partición de Hoare 0-based. Devuelve la frontera j con low <= j < high.
sub quick-partition(@arr, Int $low, Int $high --> Int) {
    my $pivot = @arr[$low + (($high - $low) div 2)];
    my $i = $low;
    my $j = $high;
    loop {
        $i++ while $i < $high && @arr[$i] < $pivot;
        $j-- while $j > $low && @arr[$j] > $pivot;
        last if $i >= $j;
        (@arr[$i], @arr[$j]) = (@arr[$j], @arr[$i]);
        $i++;
        $j--;
    }
    $j;
}

# Recurre solo la partición menor e itera la mayor: pila O(log n).
sub quick-sort-range(@arr, Int $low is copy, Int $high is copy) {
    while $low < $high {
        my $p = quick-partition(@arr, $low, $high);
        if $p - $low < $high - $p - 1 {
            quick-sort-range(@arr, $low, $p);
            $low = $p + 1;
        } else {
            quick-sort-range(@arr, $p + 1, $high);
            $high = $p;
        }
    }
}

sub quick-sort(Mu $arr --> Mu) is export {
    return Nil unless $arr.defined;
    my @buffer := $arr;
    quick-sort-range(@buffer, 0, @buffer.elems - 1) if @buffer.elems > 1;
    $arr;
}

# ===== Merge Sort: división a la mitad y fusión estable =====

# Fusiona dos listas ordenadas en un Array nuevo; la izquierda gana en igualdad.
sub merge-combine(@left, @right --> Array) {
    my @result;
    my $i = 0;
    my $j = 0;
    my $left-count = @left.elems;
    my $right-count = @right.elems;
    while $i < $left-count && $j < $right-count {
        if @left[$i] <= @right[$j] {
            @result.push(@left[$i]);
            $i++;
        } else {
            @result.push(@right[$j]);
            $j++;
        }
    }
    @result.push(@left[$i++]) while $i < $left-count;
    @result.push(@right[$j++]) while $j < $right-count;
    @result;
}

# Reconstruye por niveles; el caso base devuelve siempre un Array nuevo, incluso
# para cero o un elemento.
sub merge-sorted(@values --> Array) {
    return [@values] if @values.elems <= 1;
    my $mid = @values.elems div 2;
    my @left = merge-sorted(@values[0 ..^ $mid]);
    my @right = merge-sorted(@values[$mid .. *]);
    merge-combine(@left, @right);
}

sub merge-sort(Mu $arr --> Mu) is export {
    return Nil unless $arr.defined;
    my @values := $arr;
    merge-sorted(@values);
}

# ===== Heap Sort: max-heap plano sobre el array recibido =====

# Descenso iterativo in-place sobre el prefijo [0, n) con raíz 0-based. Con
# límites inválidos (0 <= root < n <= longitud) devuelve Nil (ausente).
sub sift-down(Mu $arr, Int:D $n, Int:D $root --> Mu) is export(:TEST) {
    return Nil unless $arr.defined;
    my @heap := $arr;
    my $length = @heap.elems;
    return Nil if $n < 1 || $n > $length || $root < 0 || $root >= $n;
    my $half = $n div 2;
    my $current = $root;
    while $current < $half {
        my $left = 2 * $current + 1;
        my $right = $left + 1;
        my $largest = $current;
        $largest = $left if @heap[$left] > @heap[$largest];
        $largest = $right if $right < $n && @heap[$right] > @heap[$largest];
        last if $largest == $current;
        (@heap[$current], @heap[$largest]) = (@heap[$largest], @heap[$current]);
        $current = $largest;
    }
    $arr;
}

# Construcción bottom-up en O(n) sobre el array recibido.
sub heap-build(Mu $arr --> Mu) is export(:TEST) {
    return Nil unless $arr.defined;
    my @heap := $arr;
    my $n = @heap.elems;
    return $arr if $n <= 1;
    my $i = ($n div 2) - 1;
    while $i >= 0 {
        sift-down($arr, $n, $i);
        $i--;
    }
    $arr;
}

sub heap-sort(Mu $arr --> Mu) is export {
    return Nil unless $arr.defined;
    my @heap := $arr;
    my $n = @heap.elems;
    return $arr if $n <= 1;
    heap-build($arr);
    my $last = $n - 1;
    while $last > 0 {
        (@heap[0], @heap[$last]) = (@heap[$last], @heap[0]);
        sift-down($arr, $last, 0);
        $last--;
    }
    $arr;
}

# ===== Red-Black Tree Sort: LLRB 2-3 persistente con contador =====

# NIL es una hoja conceptual negra: rb-is-red sobre un nodo ausente es False.
sub rb-is-red($node --> Bool) {
    $node.defined && $node.is-red;
}

# Rotación izquierda persistente: transfiere el color del enlace y reutiliza
# los subárboles sin copiar sus valores.
sub rb-rotate-left($node --> Mu) {
    my $child = $node.right;
    my $inner = RedBlackNode.new(
        key => $node.key, count => $node.count, is-red => True,
        left => $node.left, right => $child.left);
    RedBlackNode.new(
        key => $child.key, count => $child.count, is-red => $node.is-red,
        left => $inner, right => $child.right);
}

# Rotación derecha persistente: misma transferencia del color del enlace.
sub rb-rotate-right($node --> Mu) {
    my $child = $node.left;
    my $inner = RedBlackNode.new(
        key => $node.key, count => $node.count, is-red => True,
        left => $child.right, right => $node.right);
    RedBlackNode.new(
        key => $child.key, count => $child.count, is-red => $node.is-red,
        left => $child.left, right => $inner);
}

# Invierte el color del nodo y de sus dos hijos rojos.
sub rb-flip-colors($node --> Mu) {
    my $left = $node.left;
    my $right = $node.right;
    RedBlackNode.new(
        key => $node.key, count => $node.count, is-red => !$node.is-red,
        left => RedBlackNode.new(
            key => $left.key, count => $left.count, is-red => !$left.is-red,
            left => $left.left, right => $left.right),
        right => RedBlackNode.new(
            key => $right.key, count => $right.count, is-red => !$right.is-red,
            left => $right.left, right => $right.right));
}

# Inserción LLRB de referencia (2-3): reconstruye el camino y aplica las tres
# reparaciones en orden (rotar izquierda, rotar derecha, invertir colores).
# Puede devolver una raíz roja.
sub rb-insert-node($node, Int $value --> Mu) {
    my $h;
    if !$node.defined {
        $h = RedBlackNode.new(key => $value, count => 1, is-red => True);
    } else {
        my $key = $node.key;
        my $count = $node.count;
        my $red = $node.is-red;
        if $value < $key {
            $h = RedBlackNode.new(
                key => $key, count => $count, is-red => $red,
                left => rb-insert-node($node.left, $value),
                right => $node.right);
        } elsif $value > $key {
            $h = RedBlackNode.new(
                key => $key, count => $count, is-red => $red,
                left => $node.left,
                right => rb-insert-node($node.right, $value));
        } else {
            $h = RedBlackNode.new(
                key => $key, count => $count + 1, is-red => $red,
                left => $node.left, right => $node.right);
        }
    }
    my $after-left = (rb-is-red($h.right) && !rb-is-red($h.left))
        ?? rb-rotate-left($h) !! $h;
    my $after-right = (rb-is-red($after-left.left)
                       && rb-is-red($after-left.left.left))
        ?? rb-rotate-right($after-left) !! $after-left;
    (rb-is-red($after-right.left) && rb-is-red($after-right.right))
        ?? rb-flip-colors($after-right) !! $after-right;
}

# Inserción completa: repara y pinta de negro la raíz devuelta. Muta el árbol
# recibido (su raíz) y lo devuelve.
sub rb-insert(RBTree:D $tree, Int:D $value --> Mu) is export(:TEST) {
    my $root = rb-insert-node($tree.root, $value);
    $tree.set-root(RedBlackNode.new(
        key => $root.key, count => $root.count, is-red => False,
        left => $root.left, right => $root.right));
    $tree;
}

sub rb-empty(--> Mu) is export(:TEST) {
    RBTree.new;
}

# Emisión in-order en Θ(n): un solo recorrido que añade cada clave tantas veces
# como su contador; no concatena listas.
sub rb-collect($node, @out) {
    return unless $node.defined;
    rb-collect($node.left, @out);
    @out.push($node.key) for ^$node.count;
    rb-collect($node.right, @out);
}

sub rb-to-sequence(RBTree:D $tree --> Mu) is export(:TEST) {
    my @values;
    rb-collect($tree.root, @values);
    @values.List;
}

sub rb-root(RBTree:D $tree --> Mu) is export(:TEST) {
    $tree.root;
}

sub red-black-tree-sort(Mu $arr --> Mu) is export {
    return Nil unless $arr.defined;
    my $tree = RBTree.new;
    for $arr.list -> Int $value {
        rb-insert($tree, $value);
    }
    rb-to-sequence($tree);
}
