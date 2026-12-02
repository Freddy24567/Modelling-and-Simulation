(* Evaluates the notebook spec in this kernel and writes crowd_crush_exit_design.nb with outputs.
   Run from anywhere:  wolframscript -file tools/build_notebook.wls  (after python3 tools/build_notebook.py) *)
SetDirectory[ParentDirectory[DirectoryName[$InputFileName]]];
Get["tools/nb_spec.wls"];
$HistoryLength = 0;
parseBoxes[code_String] := Quiet@Check[Module[{b = UsingFrontEnd[FrontEndExecute[FrontEnd`UndocumentedTestFEParserPacket[code, False]]]},
     Which[MatchQ[b, {BoxData[_List], ___}], BoxData[RowBox[b[[1, 1]]]], MatchQ[b, {BoxData[_], ___}], First[b], True, BoxData[code]]], BoxData[code]];
nIn = 0; nMsg = 0;
mkCells[{"Input", code_}] := Module[{prints = {}, res, t},
   nIn++; Print["evaluating input ", nIn, " ..."];
   t = AbsoluteTiming[res = Block[{Print = (AppendTo[prints, Row[{##}]]; Null) &}, ToExpression[code]]][[1]];
   Print["   done in ", Round[t, 0.1], " s"];
   Join[{Cell[parseBoxes[code], "Input", CellLabel -> "In[" <> ToString[nIn] <> "]:="]},
    Cell[BoxData[UsingFrontEnd[ToBoxes[#]]], "Print"] & /@ prints,
    If[res === Null, {}, {Cell[BoxData[UsingFrontEnd[ToBoxes[res]]], "Output", CellLabel -> "Out[" <> ToString[nIn] <> "]="]}]]];
mkCells[{"Program", code_}] := {Cell[code, "Program"]};
mkCells[{style_, text_}] := {Cell[text, style]};
cells = Flatten[mkCells /@ nbItems];
nb = Notebook[cells, StyleDefinitions -> "Default.nb"];
Export["crowd_crush_exit_design.nb", nb];
Print["saved ", Length[cells], " cells, ", FileByteCount["crowd_crush_exit_design.nb"], " bytes"];
(* a PDF copy of the notebook, for reading without Mathematica *)
pdfOK = TimeConstrained[Quiet@Check[UsingFrontEnd[Module[{n = NotebookOpen[FileNameJoin[{Directory[], "crowd_crush_exit_design.nb"}], Visible -> False]},
      Export["crowd_crush_exit_design.pdf", n]; NotebookClose[n]; True]], False], 600, False];
Print["PDF copy: ", If[TrueQ[pdfOK] && FileExistsQ["crowd_crush_exit_design.pdf"], ToString[FileByteCount["crowd_crush_exit_design.pdf"]] <> " bytes", "not written"]];
Exit[];
