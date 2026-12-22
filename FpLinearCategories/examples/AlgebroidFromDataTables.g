#! @BeginChunk AlgebroidFromDataTables
#! @BeginLatexOnly
#! Suppose we want to construct the following $\mathbb{Q}$-algebroid (resp. $\mathbb{Z}$-algebroid) bounded by the relation $\{e^3=0\}$:
#! \begin{center}
#! \begin{tikzcd}
#! 0 \arrow[r, "a"] \arrow[d, "c"'] & 1 \arrow[d, "b"] \\
#! 2 \arrow[r, "d"']                & 3 \arrow[out=0,in=270, loop, "e"]
#! \end{tikzcd}
#! \end{center}
#! The bases elements of the external homs of $A$ are given by the following table:
#! \begin{table}[ht]
#! \begin{tabular}{llll}
#!  $A(0,0)=[\mathrm{id}_{0}]$ & $A(0,1)=[a]$ & $A(0,2)=[c]$ & $A(0,3)=[ab,cd,abe, cde, abe^2, cde^2]$\\
#!  $A(1,0)=[~]$ & $A(1,1)=[\mathrm{id}_{1}]$ & $A(1,2)=[~]$ & $A(1,3)=[b,be, be^2]$\\
#!  $A(2,0)=[~]$ & $A(2,1)=[~]$ & $A(2,2)=[\mathrm{id}_{2}]$ & $A(2,3)=[d, de, de^2]$\\
#!  $A(3,0)=[~]$ & $A(3,1)=[~]$ & $A(3,2)=[~]$ & $A(3,3)=[\mathrm{id}_{3}, e, e^2]$ \\
#! \end{tabular}
#! \end{table} \\
#! Each morphism in $A$ is stored as the list of its coefficients with respect to these bases, e.g.,
#! the morphism $2ab+3cde^2:0 \to 3$ is stored as $[2,0,0,0,0,3]$.
#! The data tables record the bases and how the basis elements compose with the generating morphisms $a,b,c,d,e$.
#! They consist of the following 5 entries and two optional entries:
#! \begin{itemize}
#!    \item the first entry is the ring $\mathbb{Q}$ (resp. $\mathbb{Z}$).
#!    \item the second entry is the string "q(0,1,2,3)[a:0->1,b:1->3,c:0->2,d:2->3,e:3->3]"
#!    \item the third entry is the above table of bases, in which each basis element is replaced by a word in the generating morphisms,
#!          i.e., by a list of $1$-based indices of generating morphisms.
#!          For example, $abe \in A(0,3)$ is replaced by $[1,2,5]$ because $a$, $b$ and $e$ are the first, the second and the $5$'th generating morphism,
#!          and each identity morphism is replaced by the empty word $[~]$:
#!    \begin{table}[ht]
#!    \begin{tabular}{llll}
#!     $[~~~[~~~[[]],$ & $[[1]],$ & $[[3]],$ & $[[1,2],[3,4],[1,2,5],[3,4,5],[1,2,5,5],[3,4,5,5]]~~~],$\\
#!     $~~~~[~~~[],$    & $[[]],$  & $[],$    & $[[2],[2,5],[2,5,5]]~~~],$\\
#!     $~~~~[~~~[],$    & $[],$    & $[[]],$  & $[[4],[4,5],[4,5,5]]~~~],$\\
#!     $~~~~[~~~[],$    & $[],$    & $[],$    & $[[], [5], [5,5]]~~~]~~~]$\\
#!    \end{tabular}
#!    \end{table}
#!    \item the fourth entry is an array consisting of $4$ rows and $5$ columns. For example, the $5$'th entry of the second row is the matrix of the
#!          linear map $$1\bullet(-)\bullet e=\mathrm{Hom}(1,e):\mathrm{Hom}(1,3) \to \mathrm{Hom}(1,3)$$ because $1$ is the second object and $e:3 \to 3$ is the $5$'th generating morphism in $A$.
#!          The matrix of the above linear map is clearly $[ [ 0, 1, 0 ], [ 0, 0, 1 ], [ 0, 0, 0 ] ]$:
#!          its rows correspond to the basis elements $b, be, be^2$ of $\mathrm{Hom}(1,3)$ and contain the coefficients of
#!          $b \bullet e = be$, $be \bullet e = be^2$ and $be^2 \bullet e = 0$ with respect to the same basis.
#!    \item the fifth entry is an array consisting of $4$ rows and $5$ columns. For example, the first entry of the $4$'th row is the matrix of the
#!          linear map $$a\bullet(-)\bullet 3=\mathrm{Hom}(a,3):\mathrm{Hom}(1,3) \to \mathrm{Hom}(0,3)$$ because $3$ is the $4$'th object and $a:0 \to 1$ is the first generating morphism in $A$.
#!          The matrix of the above linear map is clearly $[ [ 1, 0, 0, 0, 0, 0 ], [ 0, 0, 1, 0, 0, 0 ], [ 0, 0, 0, 0, 1, 0 ] ]$:
#!          its rows correspond to the basis elements $b, be, be^2$ of $\mathrm{Hom}(1,3)$ and contain the coefficients of
#!          $a \bullet b = ab$, $a \bullet be = abe$ and $a \bullet be^2 = abe^2$ with respect to the basis of $\mathrm{Hom}(0,3)$.
#!    \item the optional sixth entry is \texttt{true} or \texttt{false} if it is known whether $A$ is admissible, and \texttt{fail} otherwise.
#!    \item the optional seventh entry is a presentation of $A$ by defining linear relations, or \texttt{fail}.
#!          Here it consists of the single relation $e^3=0$, encoded as the quadruple $[3,3,[1],[[4,4,4]]]$:
#!          the relation is a linear combination of paths from the object with the $0$-based index $3$ to itself,
#!          it has the single coefficient $1$, and the corresponding path traverses three times the generating morphism with the $0$-based index $4$.
#! \end{itemize}
#! The generating morphisms themselves can be read off from the fourth entry:
#! since $e = \mathrm{id}_3 \bullet e$, the coefficients of $e$ form the row of the matrix of $\mathrm{Hom}(3,e)$ which corresponds to $\mathrm{id}_3$.
#! As $\mathrm{id}_3$ is the first basis element of $A(3,3)=[\mathrm{id}_{3}, e, e^2]$, this is the first row $[0,1,0]$ of $[ [ 0, 1, 0 ], [ 0, 0, 1 ], [ 0, 0, 0 ] ]$.
#! In this example each generating morphism is a basis element, but this is not required:
#! at the end of the example we construct an algebroid with two parallel generating morphisms $a = 3b$,
#! in which $b$ is the only basis element of $\mathrm{Hom}(u,v)$ and the coefficients of $a$ and $b$ are $[3]$ and $[1]$.
#! @EndLatexOnly
#! @Example
LoadPackage( "FpLinearCategories", false );
#! true
q := FinQuiver( "q(0,1,2,3)[a:0->1,b:1->3,c:0->2,d:2->3,e:3->3]" );
#! FinQuiver( "q(0,1,2,3)[a:0→1,b:1→3,c:0→2,d:2→3,e:3→3]" )
F := PathCategory( q );
#! PathCategory( FinQuiver( "q(0,1,2,3)[a:0→1,b:1→3,c:0→2,d:2→3,e:3→3]" ) )
k := HomalgFieldOfRationals( );;
kF := k[F];
#! Q-LinearClosure( PathCategory( FinQuiver( "q(0,1,2,3)[a:0→1,b:1→3,c:0→2,d:2→3,e:3→3]" ) ) )
B := kF / [ kF.e^3 ];
#! Q-LinearClosure( PathCategory( FinQuiver( "q(0,1,2,3)[a:0→1,b:1→3,c:0→2,d:2→3,e:3→3]" ) ) ) / [ 1*e^3 ]
data_tables := DataTablesOfLinearCategory( B );;
IsIdenticalObj( data_tables[1], CommutativeSemiringOfLinearCategory( B ) );
#! true
data_tables[2];
#! FinQuiver( "q(0,1,2,3)[a:0→1,b:1→3,c:0→2,d:2→3,e:3→3]" )
Perform( data_tables[3], Display );
#! [ [ [  ] ], [ [ 1 ] ], [ [ 3 ] ], [ [ 1, 2 ], [ 3, 4 ], [ 1, 2, 5 ], [ 3, 4, 5 ], [ 1, 2, 5, 5 ], [ 3, 4, 5, 5 ] ] ]
#! [ [  ], [ [  ] ], [  ], [ [ 2 ], [ 2, 5 ], [ 2, 5, 5 ] ] ]
#! [ [  ], [  ], [ [  ] ], [ [ 4 ], [ 4, 5 ], [ 4, 5, 5 ] ] ]
#! [ [  ], [  ], [  ], [ [  ], [ 5 ], [ 5, 5 ] ] ]
Perform( data_tables[4], Display );
#! [ [ [ 1 ] ], [ [ 1, 0, 0, 0, 0, 0 ] ], [ [ 1 ] ], [ [ 0, 1, 0, 0, 0, 0 ] ],
#!   [ [ 0, 0, 1, 0, 0, 0 ], [ 0, 0, 0, 1, 0, 0 ],
#!     [ 0, 0, 0, 0, 1, 0 ], [ 0, 0, 0, 0, 0, 1 ], [ 0, 0, 0, 0, 0, 0 ], [ 0, 0, 0, 0, 0, 0 ] ] ]
#! [ [  ], [ [ 1, 0, 0 ] ], [  ], [  ], [ [ 0, 1, 0 ], [ 0, 0, 1 ], [ 0, 0, 0 ] ] ]
#! [ [  ], [  ], [  ], [ [ 1, 0, 0 ] ], [ [ 0, 1, 0 ], [ 0, 0, 1 ], [ 0, 0, 0 ] ] ]
#! [ [  ], [  ], [  ], [  ], [ [ 0, 1, 0 ], [ 0, 0, 1 ], [ 0, 0, 0 ] ] ]
data_tables[6];
#! fail
data_tables[7] = SetOfDefiningLinearRelationsOfLinearCategory( B );
#! true
ViewObj( data_tables[7] );
#! [ [ 3, 3, [ 1 ], [ [ 4, 4, 4 ] ] ] ]
A := AlgebroidFromDataTables( data_tables );
#! Q-algebroid( {0,1,2,3}[a:0→1,b:1→3,c:0→2,d:2→3,e:3→3] ) defined by
#! 4 objects and 5 generating morphisms
Perform( SetOfObjects( A ), Display );
#! <(0)>
#! <(1)>
#! <(2)>
#! <(3)>
A.("0");
#! <(0)>
ObjectConstructor( A, 1 ) = A.("0");
#! true
Perform( SetOfGeneratingMorphisms( A ), Display );
#! <1*a:(0) → (1)>
#! <1*b:(1) → (3)>
#! <1*c:(0) → (2)>
#! <1*d:(2) → (3)>
#! <1*e:(3) → (3)>
Display( data_tables[3][4][4] );
#! [ [  ], [ 5 ], [ 5, 5 ] ]
Display( data_tables[4][4][5] );
#! [ [ 0, 1, 0 ], [ 0, 0, 1 ], [ 0, 0, 0 ] ]
CoefficientsList( A.("e") ) = data_tables[4][4][5][1];
#! true
HomStructure( A.("0"), A.("3") );
#! <A row module over Q of rank 6>
hom_03 := BasisOfExternalHom( A.("0"), A.("3") );;
Perform( hom_03, Display );
#! <1*a⋅b:(0) → (3)>
#! <1*c⋅d:(0) → (3)>
#! <1*a⋅b⋅e:(0) → (3)>
#! <1*c⋅d⋅e:(0) → (3)>
#! <1*a⋅b⋅e^2:(0) → (3)>
#! <1*c⋅d⋅e^2:(0) → (3)>
alpha := 2*hom_03[1] + 3*hom_03[6];
#! <2*a⋅b + 3*c⋅d⋅e^2:(0) → (3)>
alpha = MorphismConstructor( A, A.("0"), [ 2, 0, 0, 0, 0, 3 ], A.("3") );
#! true
Display( CoefficientsList( alpha ) );
#! [ 2, 0, 0, 0, 0, 3 ]
Display( IndicesOfSupportMorphisms( alpha ) );
#! [ 1, 6 ]
Display( CoefficientsOfSupportMorphisms( alpha ) );
#! [ 2, 3 ]
Perform( SupportMorphisms( alpha ), Display );
#! <1*a⋅b:(0) → (3)>
#! <1*c⋅d⋅e^2:(0) → (3)>
d := DecompositionOfMorphismInFinitelyGeneratedLinearCategory( alpha );;
Display( d );
#! [ [ 2, 3 ], [ [ 0, 1 ], [ 2, 3, 4, 4 ] ] ]
d[1][1];
#! 2
Perform( SetOfGeneratingMorphisms( A ){1 + d[2][1]}, Display );
#! <1*a:(0) → (1)>
#! <1*b:(1) → (3)>
d[1][2];
#! 3
Perform( SetOfGeneratingMorphisms( A ){1 + d[2][2]}, Display );
#! <1*c:(0) → (2)>
#! <1*d:(2) → (3)>
#! <1*e:(3) → (3)>
#! <1*e:(3) → (3)>
A.("a⋅b⋅e");
#! <1*a⋅b⋅e:(0) → (3)>
A.("abe");
#! <1*a⋅b⋅e:(0) → (3)>
PreCompose( A.("a"), A.("b") ) = A.("ab");
#! true
add_A := AdditiveClosure( A );
#! AdditiveClosure( Q-algebroid( {0,1,2,3}[a:0→1,b:1→3,c:0→2,d:2→3,e:3→3] )
#! defined by 4 objects and 5 generating morphisms )
o1 :=  RandomObject( add_A, [ [ 5 ], [ 1 ] ] );;
o2 :=  RandomObject( add_A, [ [ 5 ], [ 1 ] ] );;
f := RandomMorphism( o1, o2, 20 );;
HomStructure( o1, o2, HomStructure( f ) ) = f;
#! true
g := RandomMorphism( o2, o1, 20 );;
PreCompose( 2*f, PreCompose( 3*g, 4*f ) ) = PreCompose( PreCompose( 12*f, g ), 2*f );
#! true
IsZeroForMorphisms( PreCompose( f, WeakCokernelProjection( f ) ) );
#! true
IsZeroForMorphisms( PreCompose( WeakKernelEmbedding( f ), f ) );
#! true
freyd_B := FreydCategory( add_A );
#! Freyd( AdditiveClosure( Q-algebroid( {0,1,2,3}[a:0→1,b:1→3,c:0→2,d:2→3,
#! e:3→3] ) defined by 4 objects and 5 generating morphisms ) )
IsAbelianCategory( freyd_B );
#! true
A_op := OppositeOfObjectFiniteCategory( A );
#! Q-algebroid( {0,1,2,3}[a:1→0,b:3→1,c:2→0,d:3→2,e:3→3] ) defined by
#! 4 objects and 5 generating morphisms
A_op.("ba");
#! <1*b⋅a:(3) → (0)>
T := DirectSum( List( SetOfObjects( A ), o -> o / add_A ) );
#! <An object in AdditiveClosure( Q-algebroid( {0,1,2,3}[a:0→1,b:1→3,c:0→2,
#! d:2→3,e:3→3] ) defined by 4 objects and 5 generating morphisms ) defined
#! by 4 underlying objects>
u := RandomMorphism( T, T, 5 );;
v := RandomMorphism( T, T, 5 );;
w := RandomMorphism( T, T, 5 );;
HomStructure( PreCompose( [ u, v, w ] ) ) = PreCompose( HomStructure( v ), HomStructure( u, w ) );
#! true
ViewObj( SetOfDefiningLinearRelations( A ) );
#! [ [ 3, 3, [ 1 ], [ [ 4, 4, 4 ] ] ] ]
A_fail := AlgebroidFromDataTables(
                  Concatenation( data_tables{[ 1 .. 6 ]}, [ fail ] ) );;
Perform( SetOfDefiningLinearRelations( A_fail ), Display );
#! [ 0, 3, [ 1 ], [ [ 0, 1, 4, 4, 4 ] ] ]
#! [ 0, 3, [ 1 ], [ [ 2, 3, 4, 4, 4 ] ] ]
#! [ 1, 3, [ 1 ], [ [ 1, 4, 4, 4 ] ] ]
#! [ 2, 3, [ 1 ], [ [ 3, 4, 4, 4 ] ] ]
#! [ 3, 3, [ 1 ], [ [ 4, 4, 4 ] ] ]
ViewObj( SetOfDefiningLinearRelations( OppositeOfObjectFiniteCategory( A ) ) );
#! [ [ 3, 3, [ 1 ], [ [ 4, 4, 4 ] ] ] ]
A_5 := AlgebroidFromDataTables( data_tables{[ 1 .. 5 ]} );;
CategoryDatum( A_5 ){[ 6, 7 ]} = [ fail, fail ];
#! true
OppositeOfObjectFiniteCategory( A_5 );
#! Q-algebroid( {0,1,2,3}[a:1→0,b:3→1,c:2→0,d:3→2,e:3→3] ) defined by
#! 4 objects and 5 generating morphisms
AA := TensorProductOfAlgebroids( A, A );
#! Q-algebroid( {0⊗0,0⊗1,0⊗2,..,3⊗1,3⊗2,3⊗3}[0⊗a:0⊗0→0⊗1,0⊗b:0⊗1→0⊗3,
#! 0⊗c:0⊗0→0⊗2,..,e⊗1:3⊗1→3⊗1,e⊗2:3⊗2→3⊗2,e⊗3:3⊗3→3⊗3] ) defined
#! by 16 objects and 40 generating morphisms
ElementaryTensor( A.("0"), A.("1") );
#! <(0⊗1)>
ElementaryTensor( A.("a"), A.("b") );
#! <1*a⊗b:(0⊗1) → (1⊗3)>
ElementaryTensor( A.("0"), A.("b") );
#! <1*id(0)⊗b:(0⊗1) → (0⊗3)>
ElementaryTensor( A.("a"), A.("1") );
#! <1*a⊗id(1):(0⊗1) → (1⊗1)>
o := AA.("3⊗3");
#! <(3⊗3)>
AA.("e⊗1");
#! <1*e⊗id(1):(3⊗1) → (3⊗1)>
u := RandomMorphism( o, o, 15 );;
v := RandomMorphism( o, o, 15 );;
w := RandomMorphism( o, o, 15 );;
HomStructure( PreCompose( [ u, v, w ] ) ) = PreCompose( HomStructure( v ), HomStructure( u, w ) );
#! true
kC := k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )];;
A_ab := AlgebroidFromDataTables( kC / [ kC.a - 3 * kC.b ] );
#! Q-algebroid( {u,v}[a:u→v,b:u→v] ) defined by
#! 2 objects and 2 generating morphisms
Display( DecompositionIndicesOfBasesElements( A_ab ) );
#! [ [ [ [  ] ], [ [ 2 ] ] ], [ [  ], [ [  ] ] ] ]
Perform( SetOfGeneratingMorphisms( A_ab ), Display );
#! <3*b:(u) → (v)>
#! <1*b:(u) → (v)>
A_ab.("a") = 3 * A_ab.("b");
#! true
ViewObj( SetOfDefiningLinearRelations( A_ab ) );
#! [ [ 0, 1, [ 1, -3 ], [ [ 0 ], [ 1 ] ] ] ]
#! @EndExample
#! @EndChunk
