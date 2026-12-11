#! @Chapter Examples and Tests

#! @Section Defining relations

#! The &CAP; operation <C>SetOfDefiningRelationsOfCategory</C> returns
#! the defining relations of a category defined by a quiver algebra,
#! each as a pair of words in the generating morphisms.
#! The &CAP; operation <C>SetOfDefiningLinearRelationsOfLinearCategory</C> returns
#! the defining relations of an algebroid defined by a quiver algebra,
#! each as a linear combination of words which is zero.
#! A word lists the $0$-based positions of the generating morphisms
#! in the order in which they are traversed.

#! @Example
LoadPackage( "Algebroids", false );
#! true
q := RightQuiver( "q(u,v)[a:u->v,e:u->u,f:u->u]" );;
C := Category( q, [ [ q.e * q.e, q.e ], [ q.e * q.a, q.f * q.a ] ] );;
SetOfDefiningRelationsOfCategory( C );
#! [ [ 0, 0, [ 1, 1 ], [ 1 ] ], [ 0, 1, [ 1, 0 ], [ 2, 0 ] ] ]
SetOfDefiningRelationsOfCategory( FreeCategory( q ) );
#! [  ]
D := QuotientCategory( C, [ [ C.f, C.e ] ] );;
SetOfDefiningRelationsOfCategory( D );
#! [ [ 0, 0, [ 1, 1 ], [ 1 ] ], [ 0, 1, [ 1, 0 ], [ 2, 0 ] ],
#!   [ 0, 0, [ 2 ], [ 1 ] ] ]
kq := PathAlgebra( HomalgFieldOfRationals( ), q );;
A := Algebroid( kq, [ kq.e * kq.e - kq.e - kq.u,
                      2 * kq.e * kq.a - 3 * kq.f * kq.a ] );;
SetOfDefiningLinearRelationsOfLinearCategory( A );
#! [ [ 0, 0, [ 1, -1, -1 ], [ [ 1, 1 ], [ 1 ], [  ] ] ],
#!   [ 0, 1, [ -3, 2 ], [ [ 2, 0 ], [ 1, 0 ] ] ] ]
SetOfDefiningLinearRelationsOfLinearCategory( Algebroid( kq ) );
#! [  ]
#! @EndExample
