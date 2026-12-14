# SPDX-License-Identifier: GPL-2.0-or-later
# FpLinearCategories: Finitely presented linear categories by generating quivers and relations
#
# Declarations
#

#! @Chapter Algebroids from data tables

####################################
#
#! @Section GAP categories
#
####################################

#! @Description
#!  The &GAP; category of f.p. algebroids.
DeclareCategory( "IsFpAlgebroid",
        IsFpLinearCategory );

#! @Description
#!  The &GAP; category of cells in an f.p. algebroid.
DeclareCategory( "IsCellInFpAlgebroid",
        IsCapCategoryCell );

#! @Description
#!  The &GAP; category of objects in an f.p. algebroid.
DeclareCategory( "IsObjectInFpAlgebroid",
        FilterIntersection( IsObjectInFpLinearCategory, IsCellInFpAlgebroid ) );

#! @Description
#!  The &GAP; category of morphisms in an f.p. algebroid.
DeclareCategory( "IsMorphismInFpAlgebroid",
        FilterIntersection( IsMorphismInFpLinearCategory, IsCellInFpAlgebroid ) );

#! @Description
#!  The &GAP; category of f.p. algebroids defined by data tables.
DeclareCategory( "IsFpAlgebroidFromDataTables",
        IsFpAlgebroid );

#! @Description
#!  The &GAP; category of objects in an f.p. algebroid defined by data tables.
DeclareCategory( "IsObjectInFpAlgebroidFromDataTables",
        IsObjectInFpAlgebroid );

#! @Description
#!  The &GAP; category of morphisms in an f.p. algebroid defined by data tables.
DeclareCategory( "IsMorphismInFpAlgebroidFromDataTables",
        IsMorphismInFpAlgebroid );

####################################
#
#! @Section Constructors
#
####################################

#! @Description
#!  Construct an enriched algebroid $A$ out of the <A>data_tables</A> consisting of $7$ entries.
#!  The last two entries may be omitted, in which case the constructor sets them to <C>fail</C>,
#!  so <C>CategoryDatum</C> of the resulting algebroid always consists of $7$ entries.
#!  The idea behind the data tables is the following:
#!  each external hom of $A$ is a free $k$-module with a chosen basis,
#!  a morphism in $A$ is stored as the list of its coefficients with respect to this basis
#!  (see <C>CoefficientsList</C>),
#!  and the tables record how the basis elements compose with the generating morphisms.
#!  Below, $x \cdot y$ stands for <C>PreCompose</C>( $x$, $y$ ), i.e., $x$ is traversed first,
#!  and all indices in the entries $3$, $4$ and $5$ are $1$-based.
#!  * <A>data_tables</A>[1] is the commutative ring $k$ over which $A$ is linear.
#!  * <A>data_tables</A>[2] is the underlying quiver or a string that can be used to construct a quiver.
#!    Suppose the number of its objects is <C>nr_objs</C> and the number of its morphisms is <C>nr_mors</C>.
#!    The $i$'th object $v_i$ of the quiver is the $i$'th object of $A$ and
#!    the $j$'th morphism $m_j \colon s_j \to t_j$ of the quiver is the $j$'th generating morphism of $A$.
#!  * <A>data_tables</A>[3] (the bases): an array $L$ containing <C>nr_objs</C> rows and <C>nr_objs</C> columns.
#!    The entry $L[i][i']$ is a list with one entry for each element of the chosen basis of $\mathrm{Hom}_{A}(v_i,v_{i'})$.
#!    The entry of the basis element $b$ is a word in the generating morphisms whose value is $b$, i.e.,
#!    a list $[ j_1, \ldots, j_n ]$ of indices of generating morphisms such that $b = m_{j_1} \cdot \ldots \cdot m_{j_n}$.
#!    The empty word <C>[ ]</C> stands for an identity morphism, so it must occur in $L[i][i]$ unless $v_i$ is a zero object.
#!    If $v_i$ is a zero object, then all the lists $L[i][i']$ and $L[i'][i]$ must be empty;
#!    the constructor raises an error otherwise.
#!  * <A>data_tables</A>[4] (composing with a generating morphism from the right):
#!    an array $L$ containing <C>nr_objs</C> rows and <C>nr_mors</C> columns.
#!    The entry $L[i][j]$ is the matrix of the $k$-linear map
#!    $\mathrm{Hom}_{A}(v_i,m_j) \colon \mathrm{Hom}_{A}(v_i,s_j) \to \mathrm{Hom}_{A}(v_i,t_j), x \mapsto x \cdot m_j$
#!    with respect to the chosen bases:
#!    its $r$'th row is the list of coefficients of $b_r \cdot m_j$, where $b_r$ is the $r$'th basis element of $\mathrm{Hom}_{A}(v_i,s_j)$.
#!  * <A>data_tables</A>[5] (composing with a generating morphism from the left):
#!    an array $L$ containing <C>nr_objs</C> rows and <C>nr_mors</C> columns.
#!    The entry $L[i][j]$ is the matrix of the $k$-linear map
#!    $\mathrm{Hom}_{A}(m_j,v_i) \colon \mathrm{Hom}_{A}(t_j,v_i) \to \mathrm{Hom}_{A}(s_j,v_i), x \mapsto m_j \cdot x$
#!    with respect to the chosen bases:
#!    its $r$'th row is the list of coefficients of $m_j \cdot b_r$, where $b_r$ is the $r$'th basis element of $\mathrm{Hom}_{A}(t_j,v_i)$.
#!    The matrices in <A>data_tables</A>[4] and <A>data_tables</A>[5] must be given by their lists of rows,
#!    e.g., a $2 \times 3$ matrix as <C>[ [ 1, 0, 0 ], [ 0, 1, 0 ] ]</C> and a $2 \times 0$ matrix as <C>[ [ ], [ ] ]</C>;
#!    the constructor raises an error otherwise.
#!  * <A>data_tables</A>[6]: <C>true</C> or <C>false</C> if the admissibility of the algebroid is known, and <C>fail</C> otherwise.
#!    When not <C>fail</C>, this value is used to set the property <C>IsAdmissibleAlgebroid</C> on the resulting algebroid.
#!    An algebroid with a zero object is never admissible: if the data tables contain a zero object,
#!    then the constructor sets <C>IsAdmissibleAlgebroid</C> to <C>false</C> and raises an error if this entry is <C>true</C>.
#!  * <A>data_tables</A>[7]: a presentation of $A$ by defining linear relations among the generating morphisms, or <C>fail</C>.
#!    The presentation is given in the output format of <C>SetOfDefiningLinearRelationsOfLinearCategory</C>, i.e.,
#!    as a list of quadruples $[ s, t, [ c_1, \ldots, c_n ], [ w_1, \ldots, w_n ] ]$ where
#!    $s$ and $t$ are the $0$-based indices of the source and target objects,
#!    the $c_j$ are elements of $k$, and each $w_j$ is a list of $0$-based indices of generating morphisms forming a path from $s$ to $t$.
#!    The quadruple states that the linear combination $\sum_j c_j \cdot w_j$ is zero in $A$.
#!    When not <C>fail</C>, this list is the output of <C>SetOfDefiningLinearRelationsOfLinearCategory</C> for the resulting algebroid;
#!    the constructor verifies that the relations hold in $A$ but not that they generate all relations among the generating morphisms.
#!    When <C>fail</C> or omitted, <C>SetOfDefiningLinearRelationsOfLinearCategory</C> computes a
#!    (in general not minimal) set of defining linear relations from the remaining data tables.
#!
#!  The entries $3$, $4$ and $5$ determine the generating morphisms and the composition of $A$:
#!  * The generating morphism $m_j$ equals $\mathrm{id}_{s_j} \cdot m_j$.
#!    Hence, if $s_j = v_i$, the list of coefficients of $m_j$ is the row of the matrix <A>data_tables</A>[4][$i$][$j$]
#!    which belongs to the identity of $v_i$, i.e., the row at the position of the empty word in <A>data_tables</A>[3][$i$][$i$].
#!    If $v_i$ is a zero object, then $m_j$ is zero.
#!    In particular, a generating morphism need not be a basis element:
#!    if $m_1$ and $m_2$ are parallel with $m_1 = 3 m_2$ and $m_2$ is the only basis element of their external hom,
#!    then this row is <C>[ 3 ]</C> for $m_1$ and <C>[ 1 ]</C> for $m_2$.
#!  * If $b$ is a basis element with the word $[ j_1, \ldots, j_n ]$, then the matrix of $x \mapsto x \cdot b$ on $\mathrm{Hom}_{A}(v_i,-)$
#!    is the product of the matrices <A>data_tables</A>[4][$i$][$j_1$], $\ldots$, <A>data_tables</A>[4][$i$][$j_n$] in this order, and
#!    the matrix of $x \mapsto b \cdot x$ on $\mathrm{Hom}_{A}(-,v_i)$
#!    is the product of the matrices <A>data_tables</A>[5][$i$][$j_n$], $\ldots$, <A>data_tables</A>[5][$i$][$j_1$] in the reversed order.
#!    By linearity this yields the composition of arbitrary morphisms.
#!  * In the same way the value of an arbitrary word $[ j_1, \ldots, j_n ]$ starting at $v_i$ can be read off from the tables:
#!    its list of coefficients is the row belonging to the identity of $v_i$ in the product of the matrices
#!    <A>data_tables</A>[4][$i$][$j_1$], $\ldots$, <A>data_tables</A>[4][$i$][$j_n$].
#!
#!  For the tables to be consistent, the value of the word of the $r$'th basis element of an external hom, computed as above,
#!  must be this basis element itself, i.e., its list of coefficients must be the $r$'th unit vector.
#!  The constructor checks the shapes of the matrices but neither this condition nor that the tables define an associative composition.
#! @Arguments data_tables
#! @Returns a &CAP; category
DeclareOperation( "AlgebroidFromDataTables", [ IsDenseList ] );
#! @InsertChunk AlgebroidFromDataTables

#! @Description
#!  Returns the 7-tuple data tables of a linear category.
#! The output can be passed to the constructor <C>AlgebroidFromDataTables</C>.
#! By default the objects and the generating morphisms which are zero do not occur in the data tables.
#! This can be changed by two options:
#! * If the option <C>keep_zero_objects</C> is set to <C>true</C>, then the objects which are zero are kept.
#!   The bases of all external homs from and into such an object are empty.
#! * If the option <C>keep_zero_generating_morphisms</C> is set to <C>true</C>,
#!   then the generating morphisms which are zero are kept,
#!   except those starting or ending at an object which does not occur in the data tables.
#!
#! If both options are set to <C>true</C>, then the quiver in the data tables is the quiver of the category.
#! The 6th entry is <C>true</C> or <C>false</C> if <C>HasIsAdmissibleAlgebroid</C> holds
#! for the category, and <C>fail</C> otherwise.
#! The 7th entry consists of the defining linear relations of the category
#! (see <C>SetOfDefiningLinearRelationsOfLinearCategory</C>), rewritten in terms of
#! the objects and generating morphisms which occur in the data tables,
#! if the category can compute them, and is <C>fail</C> otherwise.
#! Both options are also accepted by <C>AlgebroidFromDataTables</C> when applied to a linear category.
#! @Arguments A
#! @Returns a list
DeclareOperation( "DataTablesOfLinearCategory", [ IsCapCategory ] );
#! @InsertChunk DataTablesOfLinearCategory

####################################
#
#! @Section Attributes
#
####################################

#! @Description
#!  The &GAP; category of quotient categories of f.p. algebroids defined by data tables.
DeclareCategory( "IsQuotientCategoryOfFpAlgebroidFromDataTables",
        FilterIntersection( IsQuotientCategory, IsFpLinearCategory ) );

#! @Description
#!  The &GAP; category of objects in quotient categories of f.p. algebroids defined by data tables.
DeclareCategory( "IsObjectInQuotientCategoryOfFpAlgebroidFromDataTables",
        FilterIntersection( IsQuotientCategoryObject, IsObjectInFpLinearCategory ) );

#! @Description
#!  The &GAP; category of morphisms in quotient categories of f.p. algebroids defined by data tables.
DeclareCategory( "IsMorphismInQuotientCategoryOfFpAlgebroidFromDataTables",
        FilterIntersection( IsQuotientCategoryMorphism, IsMorphismInFpLinearCategory ) );

#! @Description
#!  The arguments are an algebroid $A$, defined by finite data tables, and a
#!  list <A>I</A> of morphisms in $A$.  The output is the quotient category
#!  $A/\langle I\rangle$, where $\langle I\rangle$ is the two-sided ideal
#!  generated by <A>I</A>.
#!
#!  The implementation regards the Hom-bifunctor of $A$ as a presheaf on
#!  $A^{\mathrm{op}}\otimes A$.  The relations define, by the Yoneda lemma, a
#!  morphism from a direct sum of representable presheaves into this
#!  Hom-bifunctor.  Its image at $v^{\mathrm{op}}\otimes u$ is
#!  $\langle I\rangle(u,v)$, so the corresponding cokernel presents
#!  $\operatorname{Hom}_{A/\langle I\rangle}(u,v)$.
#!
#!  All these pointwise maps are finite matrices obtained from the data
#!  tables of $A$.  Hence ideal membership and quotient Hom computations use
#!  linear algebra (cokernels over a field, and lifts or Freyd-category
#!  presentations over more general computable rings).  In particular, this
#!  construction computes the quotient directly by linear algebra and avoids
#!  computing a noncommutative Groebner basis for the two-sided ideal
#!  generated by <A>I</A>.
#! @Arguments A, I
#! @Returns a &CAP; category
DeclareOperation( "QuotientCategory",
        [ IsFpAlgebroidFromDataTables, IsDenseList ] );

#! @Description
#!  The data tables used to define $A$.
#!  They always consist of $7$ entries, see <C>AlgebroidFromDataTables</C>.
#! @Arguments A
#! @Returns a record
DeclareAttribute( "CategoryDatum",
        IsFpAlgebroidFromDataTables );

#! @Description
#!  The argument is an algebroid <A>A</A>.
#!  The output is a list of lists $L$ where $L[i][j]$ is the basis of the external hom $\mathrm{Hom}_B(u,v)$ where $u$ and $v$ are $i$'th resp. $j$'th objects in $A$.
#! @Arguments A
#! @Returns a list of lists
DeclareAttribute( "BasesElements", IsFpAlgebroidFromDataTables );

CapJitAddTypeSignature( "BasesElements", [ IsFpAlgebroidFromDataTables ],
  function ( input_types )
    
    return CapJitDataTypeOfListOf(
              CapJitDataTypeOfListOf(
                CapJitDataTypeOfListOf(
                  CapJitDataTypeOfMorphismOfCategory( input_types[1].category ) ) ) );
    
end );

#! @Description
#!  The argument is an algebroid <A>A</A>.
#!  The output is a list of lists $L$ where $L[i][j]$ is the decomposition indices of the basis elements of $\mathrm{Hom}_B(u,v)$ where $u$ and $v$ are $i$'th resp. $j$'th objects in $A$.
#!  In other words, it is the third entry in the underlying defining data tables.
#! @Arguments A
#! @Returns a list of lists
DeclareAttribute( "DecompositionIndicesOfBasesElements", IsFpAlgebroidFromDataTables );

CapJitAddTypeSignature( "DecompositionIndicesOfBasesElements", [ IsFpAlgebroidFromDataTables ],
  function ( input_types )
    
    return CapJitDataTypeOfListOf(
              CapJitDataTypeOfListOf(
                CapJitDataTypeOfListOf(
                  CapJitDataTypeOfListOf( IsInt ) ) ) );
    
end );

#! @Description
#!  The argument is an algebroid <A>A</A>.
#!  The output is a list of lists $L$ where $L[i][j]$ is the labels of the basis elements of $\mathrm{Hom}_B(u,v)$ where $u$ and $v$ are $i$'th resp. $j$'th objects in $A$.
#! @Arguments A
#! @Returns a list of lists
DeclareAttribute( "LabelsOfBasesElements", IsFpAlgebroidFromDataTables );

#! @Description
#!  The argument is an algebroid <A>A</A>.
#!  The output is a list of lists $L$ where $L[i][j]$ is the latex strings of the basis elements of $\mathrm{Hom}_B(u,v)$ where $u$ and $v$ are $i$'th resp. $j$'th objects in $A$.
#! @Arguments A
#! @Returns a list of lists
DeclareAttribute( "LaTeXStringsOfBasesElements", IsFpAlgebroidFromDataTables );

DeclareAttribute( "HomomorphismStructureOnObjectsRanks", IsFpAlgebroidFromDataTables );

CapJitAddTypeSignature( "HomomorphismStructureOnObjectsRanks", [ IsFpAlgebroidFromDataTables ],
  function ( input_types )
    
    return CapJitDataTypeOfListOf(
              CapJitDataTypeOfListOf( IsInt ) );
    
end );

DeclareAttribute( "HomomorphismStructureOnMorphismsMatrices", IsFpAlgebroidFromDataTables );

CapJitAddTypeSignature( "HomomorphismStructureOnMorphismsMatrices", [ IsFpAlgebroidFromDataTables ],
  function ( input_types )
    local ring;
    
    ring := CommutativeSemiringOfLinearCategory( input_types[1].category );
    
    return CapJitDataTypeOfListOf(
              CapJitDataTypeOfListOf(
                  CapJitDataTypeOfListOf(
                      CapJitDataTypeOfListOf(
                          CapJitDataTypeOfListOf(
                              CapJitDataTypeOfListOf(
                                rec( filter := IsHomalgMatrix, ring := ring ) ) ) ) ) ) );

    
end );

#! @Description
#!  The arguments are an algebroid <A>A</A> and a non-negative integer <A>i</A>.
#!  The output is a generating set for $\mathfrak{m}^i$ where $\mathfrak{m}$ is
#!  the ideal generated by all generating morphisms in <A>A</A>.
#! @Arguments A, i
#! @Returns a list
KeyDependentOperation( "PowerOfArrowIdeal", IsFpAlgebroidFromDataTables, IsInt, ReturnTrue );

#! @Description
#!  The argument is an algebroid $A$ over a commutative ring $k$.
#!  The output is the presheaf $F_A$ defined by the Hom-bifunctor of $A$,
#!  regarded as a module over its enveloping algebroid $A^{\mathrm{op}}\otimes_k A$.
#!  See the documentation of the <C>FunctorCategories</C> package for details.
#! @Arguments A
#! @Returns a &CAP; category object
DeclareAttribute( "AlgebroidAsObjectInPreSheavesCategory", IsFpAlgebroidFromDataTables );

#! @Description
#!  The argument is a morphism $\alpha:t\to u$ in an algebroid $A$ over a
#!  commutative ring $k$, where $t$ and $u$ are objects of $A$.
#!  The output is the morphism of presheaves associated to $\alpha$.
#!  See the documentation in the <C>FunctorCategories</C> package for details.
#! @Arguments alpha
#! @Returns a &CAP; category morphism
DeclareAttribute( "AssociatedMorphismIntoAlgebroidAsObjectInPreSheavesCategory", IsMorphismInFpAlgebroidFromDataTables );

####################################
#
#! @Section Properties
#
####################################

#! @Description
#!  The arguments are an algebroid <A>A</A> linear over a field $k$.
#!  This output is <C>true</C> iff the following two conditions hold:
#!  (1) the union of all identity morphisms and all generating morphism
#!  remain linear independent in the quotient category $C/\mathfrak{m}^2$;
#!  (2) $\mathfrak{m}^i=0$ for some $i\in\mathbb{N}$,
#!  where $\mathfrak{m}^i=$<C>PowerOfArrowIdeal</C>(<A>A</A>,$i$).
#! @Arguments A, i
#! @Returns a list
DeclareProperty( "IsAdmissibleAlgebroid", IsFpAlgebroidFromDataTables );
#! @InsertChunk AdmissibleAlgebroidFromDataTables

####################################
#
#! @Section Operations
#
####################################

#! @Description
#!  The arguments are an algebroid <A>A</A> and a string <A>optional_string</A>.
#!  This operation assigns the objects of <A>A</A> to global variables.
#!  Names of the variables are the concatenation of the labels of the objects of <A>A</A> with <A>optional_string</A>.
#!  The default value of <A>optional_string</A> is the empty string.
#! @Arguments A [, optional_string]
#! @Returns nothing
DeclareOperation( "AssignSetOfObjects",
        [ IsFpAlgebroidFromDataTables, IsString ] );

#! @Description
#!  The arguments are an algebroid <A>A</A> and a string <A>optional_string</A>.
#!  This operation assigns the generating morphisms of <A>A</A> to global variables.
#!  Names of the variables are the concatenation of the labels of the generating morphisms of <A>A</A> with <A>optional_string</A>.
#!  The default value of <A>optional_string</A> is the empty string.
#! @Arguments A [, optional_string]
#! @Returns nothing
DeclareOperation( "AssignSetOfGeneratingMorphisms",
        [ IsFpAlgebroidFromDataTables, IsString ] );

#! @Description
#!  The argument is an object <A>v</A> in an algebroid <A>A</A>.
#!  The output is the index of <A>v</A> in <C>SetOfObjects</C>(<A>A</A>).
#! @Arguments v
#! @Returns an integer
DeclareAttribute( "ObjectIndex", IsObjectInFpAlgebroidFromDataTables );

CapJitAddTypeSignature( "ObjectIndex", [ IsObjectInFpAlgebroidFromDataTables ], IsInt );

#! @Description
#!  The argument is a morphism <A>alpha</A> in an algebroid <A>A</A>.
#!  The output is the list of coefficients of <A>alpha</A> with respect to the basis of external hom $\mathrm{Hom}_B(u,v)$ where $u$ and $v$ are source resp. target of <A>alpha</A>.
#! @Arguments alpha
#! @Returns a &CAP; category morphism
DeclareAttribute( "CoefficientsList", IsMorphismInFpAlgebroidFromDataTables );

CapJitAddTypeSignature( "CoefficientsList", [ IsMorphismInFpAlgebroidFromDataTables ], function ( input_types )
    
    return CapJitDataTypeOfListOf( CapJitDataTypeOfElementOfRing( CategoryDatum( input_types[1].category )[1] ) );
    
end );

#! @Description
#!  The argument is a morphism <A>alpha</A> in an algebroid <A>A</A>.
#!  The output is the indices of the non-zero entries of <C>CoefficientsList</C>(<A>alpha</A>).
#! @Arguments alpha
#! @Returns a &CAP; category morphism
DeclareAttribute( "IndicesOfSupportMorphisms", IsMorphismInFpAlgebroidFromDataTables );

CapJitAddTypeSignature( "IndicesOfSupportMorphisms", [ IsMorphismInFpAlgebroidFromDataTables ], function ( input_types )
    
    return CapJitDataTypeOfListOf( IsInt );
    
end );

#! @Description
#!  The argument is a morphism <A>alpha</A> in an algebroid <A>A</A>.
#!  The output is the list of elements in <C>CoefficientsList</C>(<A>alpha</A>) that correspond to <C>IndicesOfSupportMorphisms</C>(<A>alpha</A>).
#! @Arguments alpha
#! @Returns a &CAP; category morphism
DeclareAttribute( "CoefficientsOfSupportMorphisms", IsMorphismInFpAlgebroidFromDataTables );

#! @Description
#!  The argument is a morphism <A>alpha</A> from <A>u</A> to <A>v</A> in an algebroid <A>A</A>.
#!  The output is the list of elements in <C>BasisOfExternalHom</C>(<A>u,v</A>) that correspond to <C>IndicesOfSupportMorphisms</C>(<A>alpha</A>).
#! @Arguments alpha
#! @Returns a &CAP; category morphism
DeclareAttribute( "SupportMorphisms", IsMorphismInFpAlgebroidFromDataTables );

#! @Description
#!  The argument is a morphism <A>alpha</A> in an algebroid $A$ (over a commutative ring $k$).
#!  The output is a list of pairs $L=[[c_1,l_1],..,[c_n,l_n]]$ where for each $i=1,\dots,n$,
#!  $c_i$ is a non-zero element in $k$ and $l_i$ is either a list containing an identity morphism or a list of (precomposable) generating morphisms such that
#!  <A>alpha</A> = $c_1\cdot\mathrm{PreCompose}(l_1)+..+c_n\cdot\mathrm{PreCompose}(l_n)$.
#! @Arguments alpha
#! @Returns a list of pairs
DeclareAttribute( "DecompositionOfMorphismInAlgebroid",
        IsMorphismInFpAlgebroidFromDataTables );

#! @Description
#!  The argument is a morphism <A>alpha</A> in an algebroid $A$ (over a commutative ring $k$).
#!  The output is a list of pairs $L=[[c_1,l_1],..,[c_n,l_n]]$ where for each $i=1,\dots,n$,
#!  $c_i$ is a non-zero element in $k$ and $l_i$ is either the empty-list or a list of **indices** of (precomposable) generating morphisms.
#!  The output can be used to compute <C>DecompositionOfMorphismInAlgebroid</C>(<A>alpha</A>).
#! @Arguments alpha
#! @Returns a list of pairs
DeclareAttribute( "DecompositionIndicesOfMorphismInAlgebroid",
        IsMorphismInFpAlgebroidFromDataTables );

#! @Description
#!  The arguments are two algebroids <A>A</A> and <A>B</A>.
#!  The output is the tensor product algebroid <A>A</A>$\otimes$<A>B</A>.
#! @Arguments A, B
#! @Returns a &CAP; category
DeclareOperation( "TensorProductOfAlgebroids",
            [ IsFpAlgebroidFromDataTables, IsFpAlgebroidFromDataTables ] );

#= comment for Julia
#! @Description
#!  Delegates to <C>TensorProductOfAlgebroids</C>(<A>A</A>,<A>B</A>).
#! @Arguments A, B
#! @Returns a &CAP; category
DeclareOperation( "\*",
            [ IsFpAlgebroidFromDataTables, IsFpAlgebroidFromDataTables ] );
# =#

#! @Description
#!  The arguments are two objects <A>a</A>, <A>b</A> and a tensor product algebroid <A>T</A>$=A\otimes B$ where <A>a</A> and <A>b</A> belong to $A$ resp. $B$.
#!  The output is the object $a\otimes b$ in <A>T</A>.
#! @Arguments a, b, T
#! @Returns a &CAP; category object
DeclareOperation( "ElementaryTensor",
            [ IsObjectInFpAlgebroidFromDataTables, IsObjectInFpAlgebroidFromDataTables, IsFpAlgebroidFromDataTables ] );

#! @Description
#!  The arguments are two morphisms <A>f</A>, <A>g</A> and a tensor product algebroid <A>T</A>$=A\otimes B$ where <A>f</A> and <A>g</A> belong to $A$ resp. $B$.
#!  The output is the morphism $f\otimes g$ in <A>T</A>.
#! @Arguments f, g, T
#! @Returns a &CAP; category morphism
DeclareOperation( "ElementaryTensor",
            [ IsMorphismInFpAlgebroidFromDataTables, IsMorphismInFpAlgebroidFromDataTables, IsFpAlgebroidFromDataTables ] );

