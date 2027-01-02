@echo off
:wait10
if exist .gen_run10 timeout /t 1
if exist .gen_run10 goto :wait10
mkdir .gen_run10


del bundle_lib.pdf
del bundle_test.pdf
del bundle_gen.pdf
del bundle.zip 



if exist bundle_add.pdf del bundle_add.pdf
set add_file=0
dir /a /b "add_file\" 2>nul | findstr "^" >nul && set add_file=1
@echo on
if "%add_file%" == "1" start /min /low "" py file_bundle_tool.py bundle add_file\*.* -o bundle_add.pdf


copy draw_lib.py nul >NUL
python draw_lib_meta.py draw_lib.py --write
start /min /low "" cmd /c copy draw_lib.py test2 ^& copy patch_lib.py test2 ^& copy file_bundle_tool.py test2 ^& py file_bundle_tool.py bundle patch_lib.py パッチサンプル.py test2\test*.py  test2\slowtest*.py  test2\tooltest*.py -o bundle_test.pdf


start /min /low "" py file_bundle_tool.py bundle patch_lib.py パッチサンプル.py draw_lib_meta.py gen_split.py gen_docs.py gen_docs_manual.md gen_docs_figures.py gen_docs_figure_runner.py gen_docs_site.css gen_docs_site.js gen_docs_site.py gen_io.py -o bundle_gen.pdf 


py gen_split.py
py gen_docs.py update 
py file_bundle_tool.py bundle softwrap.py patch_lib.py パッチサンプル.py dist\blocks_full\*.py -o bundle_lib.pdf






@echo on
:wait2
timeout /t 1 >NUL
if not exist bundle_lib.pdf goto :wait2
if not exist bundle_gen.pdf goto :wait2
if not exist bundle_test.pdf goto :wait2
if "%add_file%" == "1" if not exist bundle_add.pdf goto :wait2
set x=""
if "%add_file%" == "1" set x=bundle_add.pdf
if exist sim_src\__pycache__ rmdir /s /q sim_src\__pycache__
start /min "" cmd /c python -m zipfile -c bundle.zip.tmp bundle_gen.pdf bundle_lib.pdf bundle_test.pdf file_bundle_tool.py dl.py ucut.py instructions.md instructions_ref.md %x% sim_src ^&^& move /y bundle.zip.tmp bundle.zip
@echo zip done
cmd /c git_up.bat bundle.zip


rmdir .gen_run10


@echo off
:wait20
if exist .gen_run20 timeout /t 5
if exist .gen_run20 goto :wait20
mkdir .gen_run20
@echo on

pushd C:\work
call .\build123d-venv\Scripts\activate.bat
popd
@echo on
start /wait /min /low "" cmd /c python gen_docs_figures.py build
start /wait /min /low "" cmd /c py gen_docs_site.py --no-sim

rmdir .gen_run20


@echo off
:wait30
if exist .gen_run30 timeout /t 5
if exist .gen_run30 goto :wait30
mkdir .gen_run30
@echo on

start /wait /min /low "" cmd /c @echo gen_docs_site.py ^& py gen_docs_site.py

rmdir .gen_run30




