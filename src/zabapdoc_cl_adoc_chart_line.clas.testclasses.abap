CLASS ltcl_line DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    "! The commands of a path, joined
    METHODS commands
      IMPORTING
        path          TYPE zabapdoc_if_adoc_chart_draw=>ty_t_segment
      RETURNING
        VALUE(result) TYPE string.

    METHODS circle FOR TESTING.
    METHODS square FOR TESTING.
    METHODS triangle_and_diamond FOR TESTING.
    METHODS shapes_repeat FOR TESTING.

ENDCLASS.


CLASS ltcl_line IMPLEMENTATION.

  METHOD commands.

    LOOP AT path INTO DATA(ls_segment).
      result = result && ls_segment-command.
    ENDLOOP.

  ENDMETHOD.

  METHOD circle.

    " two half circles around 100, 50
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zabapdoc_if_adoc_chart_draw=>ty_t_segment(
                  ( command = `M` x = 96 y = 50 )
                  ( command = `A` x = 104 y = 50 radius = 4 sweep = abap_true )
                  ( command = `A` x = 96 y = 50 radius = 4 sweep = abap_true )
                  ( command = `Z` ) )
        act = zabapdoc_cl_adoc_chart_line=>marker( x      = 100
                                                    y      = 50
                                                    series = 1 ) ).

  ENDMETHOD.

  METHOD square.

    DATA(lt_path) = zabapdoc_cl_adoc_chart_line=>marker( x      = 100
                                                          y      = 50
                                                          series = 2
                                                          size   = 10 ).
    cl_abap_unit_assert=>assert_equals( exp = `MLLLZ`
                                        act = commands( lt_path ) ).
    " 85 % of the size: a square looks larger than a circle of its size
    cl_abap_unit_assert=>assert_equals( exp = VALUE zabapdoc_if_adoc_chart_draw=>ty_s_segment( command = `M` x = '91.5' y = '41.5' )
                                        act = lt_path[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE zabapdoc_if_adoc_chart_draw=>ty_s_segment( command = `L` x = '108.5' y = '58.5' )
                                        act = lt_path[ 3 ] ).

  ENDMETHOD.

  METHOD triangle_and_diamond.

    DATA(lt_triangle) = zabapdoc_cl_adoc_chart_line=>marker( x      = 0
                                                              y      = 0
                                                              series = 3
                                                              size   = 10 ).
    cl_abap_unit_assert=>assert_equals( exp = `MLLZ`
                                        act = commands( lt_triangle ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE zabapdoc_if_adoc_chart_draw=>ty_s_segment( command = `M` x = 0 y = '-11.5' )
                                        act = lt_triangle[ 1 ] ).
    DATA(lt_diamond) = zabapdoc_cl_adoc_chart_line=>marker( x      = 0
                                                             y      = 0
                                                             series = 4
                                                             size   = 10 ).
    cl_abap_unit_assert=>assert_equals( exp = `MLLLZ`
                                        act = commands( lt_diamond ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE zabapdoc_if_adoc_chart_draw=>ty_s_segment( command = `L` x = 12 y = 0 )
                                        act = lt_diamond[ 2 ] ).

  ENDMETHOD.

  METHOD shapes_repeat.

    " the fifth series is a circle again
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_chart_line=>marker( x      = 1
                                                                                    y      = 2
                                                                                    series = 1 )
                                        act = zabapdoc_cl_adoc_chart_line=>marker( x      = 1
                                                                                    y      = 2
                                                                                    series = 5 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `MAAZ`
                                        act = commands( zabapdoc_cl_adoc_chart_line=>marker( x      = 1
                                                                                              y      = 2
                                                                                              series = 0 ) ) ).

  ENDMETHOD.

ENDCLASS.
