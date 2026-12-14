# SPDX-License-Identifier: GPL-2.0-or-later
# FpLinearCategories: Finitely presented linear categories by generating quivers and relations
#
# Implementations
#

## The input is a linear category B and the lists of the (1-based) positions of those objects resp. generating morphisms of B
## which occur in the data tables of B. The objects and the generating morphisms which do not occur there must be zero.
## The output is the 7th entry of the data tables of B:
## the defining linear relations of B rewritten in terms of the remaining objects and generating morphisms,
## or `fail` if B cannot compute its defining linear relations.
## The identities of the removed objects and the words containing a removed generating morphism
## are zero and are dropped from the relations.
BindGlobal( "DEFINING_LINEAR_RELATIONS_FOR_DATA_TABLES_OF_LINEAR_CATEGORY",
  
  function ( B, support_objs, support_gmors )
    local relations;
    
    if not CanCompute( B, "SetOfDefiningLinearRelationsOfLinearCategory" ) then
        return fail;
    fi;
    
    relations := Filtered( SetOfDefiningLinearRelationsOfLinearCategory( B ),
                         r -> 1 + r[1] in support_objs and 1 + r[2] in support_objs );
    
    relations := List( relations,
                   function ( r )
                     local positions;
                     
                     positions := Filtered( [ 1 .. Length( r[4] ) ], i -> ForAll( r[4][i], j -> 1 + j in support_gmors ) );
                     
                     return NTuple( 4,
                                    -1 + SafePosition( support_objs, 1 + r[1] ),
                                    -1 + SafePosition( support_objs, 1 + r[2] ),
                                    r[3]{positions},
                                    List( r[4]{positions}, word -> List( word, j -> -1 + SafePosition( support_gmors, 1 + j ) ) ) );
                     
                   end );
    
    return Filtered( relations, r -> not IsEmpty( r[3] ) );
    
end );

##
BindGlobal( "DATA_TABLES_OF_CATEGORY_FOR_LINEAR_CLOSURE_OF_PATH_CATEGORY_OR_QUOTIENT_OF_PATH_CATEGORY",
  
  function ( kC )
    local C, q, objs, gmors, external_homs, is_admissible;
    
    if not HasRangeCategoryOfHomomorphismStructure( kC ) then
        Error( "the linear closure category passed to 'DataTablesOfLinearCategory' must be hom-finite!\n" );
    fi;
    
    C := UnderlyingCategory( kC );
    
    q := UnderlyingQuiver( C );
    
    objs := SetOfObjects( kC );
    
    gmors := SetOfGeneratingMorphisms( kC );
    
    external_homs :=  List( objs, s -> List( objs, t -> BasisOfExternalHom( kC, s, t ) ) );
    
    if HasIsAdmissibleAlgebroid( kC ) then
        is_admissible := IsAdmissibleAlgebroid( kC );
    else
        is_admissible := fail;
    fi;
    
    return NTuple( 7,
              #coefficients_ring,
              UnderlyingRing( kC ),
              #quiver
              q,
              #decomposition_indices_of_bases_elements
              List( external_homs,
                s -> List( s, hom_st -> List( hom_st, m -> MorphismIndices( CanonicalRepresentative( SupportMorphisms( m )[1] ) ) ) ) ),
              # hom_structure_objs_gmors
              List( objs,
                o -> List( gmors,
                  gm -> EntriesOfHomalgMatrixAsListList( UnderlyingMatrix( HomomorphismStructureOnMorphisms( kC, IdentityMorphism( kC, o ), gm ) ) ) ) ),
              #hom_structure_gmors_objs
              List( objs,
                o -> List( gmors,
                  gm -> EntriesOfHomalgMatrixAsListList( UnderlyingMatrix( HomomorphismStructureOnMorphisms( kC, gm, IdentityMorphism( kC, o ) ) ) ) ) ),
              is_admissible,
              #defining_linear_relations
              DEFINING_LINEAR_RELATIONS_FOR_DATA_TABLES_OF_LINEAR_CATEGORY( kC, [ 1 .. Length( objs ) ], [ 1 .. Length( gmors ) ] ) );
    
end );

##
BindGlobal( "DATA_TABLES_OF_CATEGORY_FOR_QUOTIENT_CATEGORY_OF_LINEAR_CLOSURE_OF_PATH_CATEGORY_OR_QUOTIENT_OF_PATH_CATEGORY",
  
  function ( quo_kC, keep_zero_objects, keep_zero_generating_morphisms )
    local kC, C, all_objs, support_objs, objs, all_gmors, support_gmors, gmors, q, is_admissible;
    
    if not HasRangeCategoryOfHomomorphismStructure( quo_kC ) then
        Error( "the quotient category passed to 'DataTablesOfLinearCategory' must be hom-finite!" );
    fi;
    
    if HasIsAdmissibleAlgebroid( quo_kC ) then
        is_admissible := IsAdmissibleAlgebroid( quo_kC );
    else
        is_admissible := fail;
    fi;
    
    all_objs := SetOfObjects( quo_kC );
    
    if keep_zero_objects then
        support_objs := [ 1 .. Length( all_objs ) ];
    else
        support_objs := PositionsProperty( all_objs, o -> not IsZero( o ) );
    fi;
    
    objs := all_objs{support_objs};
    
    q := UnderlyingQuiver( quo_kC );
    
    all_gmors := SetOfGeneratingMorphisms( quo_kC );
    
    if keep_zero_generating_morphisms then
        ## only the generating morphisms starting or ending at a removed object are removed
        support_gmors := Filtered( [ 1 .. Length( all_gmors ) ], j -> IndicesOfSources( q )[j] in support_objs and IndicesOfTargets( q )[j] in support_objs );
    else
        support_gmors := PositionsProperty( all_gmors, m -> not IsZero( m ) );
    fi;
    
    gmors := all_gmors{support_gmors};
    
    if Length( objs ) <> Length( all_objs ) or Length( gmors ) <> Length( all_gmors ) then
      
      q := FinQuiver(
              NTuple( 3,
                "q",
                NTuple( 3,
                  Length( support_objs ),
                  LabelsOfObjects( q ){support_objs},
                  LaTeXStringsOfObjects( q ){support_objs} ),
                NTuple( 5,
                  Length( support_gmors ),
                  List( IndicesOfSources( q ){support_gmors}, s -> SafePosition( support_objs, s ) ),
                  List( IndicesOfTargets( q ){support_gmors}, t -> SafePosition( support_objs, t ) ),
                  LabelsOfMorphisms( q ){support_gmors},
                  LaTeXStringsOfMorphisms( q ){support_gmors} ) ) );
      
    fi;
    
    return NTuple( 7,
              #coefficients_ring,
              CommutativeSemiringOfLinearCategory( quo_kC ),
              #quiver
              q,
              #decomposition_indices_of_bases_elements
              List( objs, s -> List( objs, t -> List( BasisOfExternalHom( quo_kC, s, t ), m ->
                List( MorphismIndices( CanonicalRepresentative( SupportMorphisms( CanonicalRepresentative( m ) )[1] ) ), index -> Position( support_gmors, index ) ) ) ) ),
              # hom_structure_objs_gmors
              List( objs, o -> List( gmors, gm ->
                EntriesOfHomalgMatrixAsListList( UnderlyingMatrix( HomomorphismStructureOnMorphisms( quo_kC, IdentityMorphism( quo_kC, o ), gm ) ) ) ) ),
              #hom_structure_gmors_objs
              List( objs, o -> List( gmors, gm ->
                EntriesOfHomalgMatrixAsListList( UnderlyingMatrix( HomomorphismStructureOnMorphisms( quo_kC, gm, IdentityMorphism( quo_kC, o ) ) ) ) ) ),
              is_admissible,
              #defining_linear_relations
              DEFINING_LINEAR_RELATIONS_FOR_DATA_TABLES_OF_LINEAR_CATEGORY( quo_kC, support_objs, support_gmors ) );
    
end );

##
BindGlobal( "DATA_TABLES_OF_CATEGORY_FOR_QUOTIENT_CATEGORY_OF_ALGEBROID_FROM_DATA_TABLES",
  
  function ( qA, keep_zero_objects, keep_zero_generating_morphisms )
    local A, all_objs, support_objs, objs, all_gmors, support_gmors, gmors, q, is_admissible;
    
    if not HasRangeCategoryOfHomomorphismStructure( qA ) then
        Error( "the quotient category passed to 'DataTablesOfLinearCategory' must be hom-finite!\n" );
    fi;
    
    if not IsCategoryOfRows( RangeCategoryOfHomomorphismStructure( qA ) ) then
        Error( "the range category of Hom-Structure must be a category of rows!\n" );
    fi;
    
    A := AmbientCategory( qA );
    
    if not IsFpAlgebroidFromDataTables( A ) then
        Error( "the ambient category of the passed category must be an algebroid from data-tables!\n" );
    fi;
    
    if HasIsAdmissibleAlgebroid( qA ) then
        is_admissible := IsAdmissibleAlgebroid( qA );
    else
        is_admissible := fail;
    fi;
    
    all_objs := List( SetOfObjects( A ), o -> ObjectConstructor( qA, o ) );
    
    if keep_zero_objects then
        support_objs := [ 1 .. Length( all_objs ) ];
    else
        support_objs := PositionsProperty( all_objs, o -> not IsZero( o ) );
    fi;
    
    objs := all_objs{support_objs};
    
    q := UnderlyingQuiver( A );
    
    all_gmors := List( SetOfGeneratingMorphisms( A ), m -> MorphismConstructor( qA, ObjectConstructor( qA, Source( m ) ), m, ObjectConstructor( qA, Target( m ) ) ) );
    
    if keep_zero_generating_morphisms then
        ## only the generating morphisms starting or ending at a removed object are removed
        support_gmors := Filtered( [ 1 .. Length( all_gmors ) ], j -> IndicesOfSources( q )[j] in support_objs and IndicesOfTargets( q )[j] in support_objs );
    else
        support_gmors := PositionsProperty( all_gmors, m -> not IsZero( m ) );
    fi;
    
    gmors := all_gmors{support_gmors};
    
    if Length( objs ) <> Length( all_objs ) or Length( gmors ) <> Length( all_gmors ) then
      
      q := FinQuiver(
              NTuple( 3,
                "q",
                NTuple( 3,
                  Length( support_objs ),
                  LabelsOfObjects( q ){support_objs},
                  LaTeXStringsOfObjects( q ){support_objs} ),
                NTuple( 5,
                  Length( support_gmors ),
                  List( IndicesOfSources( q ){support_gmors}, s -> SafePosition( support_objs, s ) ),
                  List( IndicesOfTargets( q ){support_gmors}, t -> SafePosition( support_objs, t ) ),
                  LabelsOfMorphisms( q ){support_gmors},
                  LaTeXStringsOfMorphisms( q ){support_gmors} ) ) );
      
    fi;
    
    return NTuple( 7,
              CommutativeSemiringOfLinearCategory( A ),
              q,
              List( objs, s -> List( objs, t -> List( BasisOfExternalHom( qA, s, t ), m ->
                List( DecompositionOfMorphismInFinitelyGeneratedLinearCategory( A, MorphismDatum( qA, m ) )[2][1], index -> SafePosition( support_gmors, 1 + index ) ) ) ) ),
              List( objs, o -> List( gmors, gm ->
                EntriesOfHomalgMatrixAsListList( UnderlyingMatrix( HomomorphismStructureOnMorphisms( qA, IdentityMorphism( qA, o ), gm ) ) ) ) ),
              List( objs, o -> List( gmors, gm ->
                EntriesOfHomalgMatrixAsListList( UnderlyingMatrix( HomomorphismStructureOnMorphisms( qA, gm, IdentityMorphism( qA, o ) ) ) ) ) ),
              is_admissible,
              DEFINING_LINEAR_RELATIONS_FOR_DATA_TABLES_OF_LINEAR_CATEGORY( qA, support_objs, support_gmors ) );
    
end );

##
InstallMethod( DataTablesOfLinearCategory,
          [ IsCapCategory ],
          
  FunctionWithNamedArguments(
  [
    [ "keep_zero_objects", false ],
    [ "keep_zero_generating_morphisms", false ],
  ],
  function ( CAP_NAMED_ARGUMENTS, kC )
    local C;
    
    if IsLinearClosure( kC ) then
        
        C := UnderlyingCategory( kC );
          
        if (IsPathCategory( C ) or IsQuotientOfPathCategory( C ))  then
          
          ## the objects and the generating morphisms of such a linear closure are never zero
          return CallFuncListAtRuntime( DATA_TABLES_OF_CATEGORY_FOR_LINEAR_CLOSURE_OF_PATH_CATEGORY_OR_QUOTIENT_OF_PATH_CATEGORY, [ kC ] );
          
        fi;
        
    elif IsQuotientCategory( kC ) then
        
        C := AmbientCategory( kC );
        
        if IsFpAlgebroidFromDataTables( C ) then
            
            return CallFuncListAtRuntime( DATA_TABLES_OF_CATEGORY_FOR_QUOTIENT_CATEGORY_OF_ALGEBROID_FROM_DATA_TABLES,
                           [ kC, CAP_NAMED_ARGUMENTS.keep_zero_objects, CAP_NAMED_ARGUMENTS.keep_zero_generating_morphisms ] );
            
        elif IsLinearClosure( C ) then
            
            if IsPathCategory( UnderlyingCategory( C ) ) or IsQuotientOfPathCategory( UnderlyingCategory( C ) ) then
                
                return CallFuncListAtRuntime( DATA_TABLES_OF_CATEGORY_FOR_QUOTIENT_CATEGORY_OF_LINEAR_CLOSURE_OF_PATH_CATEGORY_OR_QUOTIENT_OF_PATH_CATEGORY,
                               [ kC, CAP_NAMED_ARGUMENTS.keep_zero_objects, CAP_NAMED_ARGUMENTS.keep_zero_generating_morphisms ] );
                
            fi;
            
        fi;
        
    fi;
    
    TryNextMethod( );
    
end ) );
