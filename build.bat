@echo off

if not exist "bin" (mkdir "bin")

odin run src -debug -out:bin/one_weekend.exe