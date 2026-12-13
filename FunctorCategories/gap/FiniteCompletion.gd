# SPDX-License-Identifier: GPL-2.0-or-later
# FunctorCategories: Categories of functors
#
# Declarations
#

#! @Chapter Finite completion of a finitely presented (linear) category

####################################
#
#! @Section &GAP; Categories
#
####################################

#! @Description
#!  The &GAP; category of a finite completion category.
#! @Arguments category
DeclareCategory( "IsFiniteCompletion",
        IsWrapperCapCategory );

#! @Description
#!  The &GAP; category of cells in a finite completion category.
#! @Arguments cell
DeclareCategory( "IsCellInFiniteCompletion",
        IsCapCategoryCell );

#! @Description
#!  The &GAP; category of objects in a finite completion category.
#! @Arguments obj
DeclareCategory( "IsObjectInFiniteCompletion",
        FilterIntersection( IsWrapperCapCategoryObject, IsCellInFiniteCompletion ) );

#! @Description
#!  The &GAP; category of morphisms in a finite completion category.
#! @Arguments mor
DeclareCategory( "IsMorphismInFiniteCompletion",
        FilterIntersection( IsWrapperCapCategoryMorphism, IsCellInFiniteCompletion ) );

####################################
#
#! @Section Attributes
#
####################################

#! @Arguments finite_completion
DeclareAttribute( "UnderlyingCategory",
        IsFiniteCompletion );

#! @Arguments finite_completion
#! @Returns a &CAP; functor
DeclareAttribute( "EmbeddingOfUnderlyingCategory",
        IsFiniteCompletion );

####################################
#
#! @Section Constructors
#
####################################

#! @Description
#!  Construct a finite completion category.
#! @Returns a &CAP; category
#! @Arguments B
#! @Group FiniteCompletion
DeclareOperation( "FiniteCompletion",
        [ IsCapCategory ] );
#! @InsertChunk RelativeDiagonalEmbedding

#! @Arguments B, H
#! @Group FiniteCompletion
DeclareOperationWithCache( "FiniteCompletion",
        [ IsCapCategory, IsCapCategory ] );
