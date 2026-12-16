CLASS ltcl_bar DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    "! Two categories, three series: 10, -5, 20 and 0, 30, -15
    METHODS data
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_chart=>ty_s_data.

    METHODS grouped FOR TESTING.
    METHODS stacked FOR TESTING.

ENDCLASS.


CLASS ltcl_bar IMPLEMENTATION.

  METHOD data.

    result = VALUE #( t_category = VALUE #( ( `A` ) ( `B` ) )
                      t_series   = VALUE #( ( label = `one`   t_value = VALUE #( ( '10' ) ( '0' ) ) )
                                            ( label = `two`   t_value = VALUE #( ( '-5' ) ( '30' ) ) )
                                            ( label = `three` t_value = VALUE #( ( '20' ) ( '-15' ) ) ) ) ).

  ENDMETHOD.

  METHOD grouped.

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_chart_bar=>ty_t_segment(
                  ( category = 1 series = 1 from = 0 to = '10'  slot = 1 slots = 3 )
                  ( category = 1 series = 2 from = 0 to = '-5'  slot = 2 slots = 3 )
                  ( category = 1 series = 3 from = 0 to = '20'  slot = 3 slots = 3 )
                  ( category = 2 series = 1 from = 0 to = '0'   slot = 1 slots = 3 )
                  ( category = 2 series = 2 from = 0 to = '30'  slot = 2 slots = 3 )
                  ( category = 2 series = 3 from = 0 to = '-15' slot = 3 slots = 3 ) )
        act = zabaputil_cl_util_chart_bar=>segments( data    = data( )
                                                     stacked = abap_false ) ).

  ENDMETHOD.

  METHOD stacked.

    " positive values up from zero, negative ones down from it
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabaputil_cl_util_chart_bar=>ty_t_segment(
                  ( category = 1 series = 1 from = '0'   to = '10'  slot = 1 slots = 1 )
                  ( category = 1 series = 2 from = '0'   to = '-5'  slot = 1 slots = 1 )
                  ( category = 1 series = 3 from = '10'  to = '30'  slot = 1 slots = 1 )
                  ( category = 2 series = 1 from = '0'   to = '0'   slot = 1 slots = 1 )
                  ( category = 2 series = 2 from = '0'   to = '30'  slot = 1 slots = 1 )
                  ( category = 2 series = 3 from = '0'   to = '-15' slot = 1 slots = 1 ) )
        act = zabaputil_cl_util_chart_bar=>segments( data    = data( )
                                                     stacked = abap_true ) ).

  ENDMETHOD.

ENDCLASS.
