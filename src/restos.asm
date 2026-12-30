; ==========================================================================
; WEC LE MANS - MSX (Imagine Software) - lo que sobra al final de los dos primeros ficheros
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0d25d


; ----------------------------------------------------------------------
; DATOS bits_al_reves_repetidos: Un trozo de la tabla que da la vuelta a los
;   bits, la misma de 0xC010 del juego. No se copia a ningun sitio
;   0xd25d..0xd301  (164 bytes)
DATA_bits_al_reves_repetidos:
	defb 010h,090h,050h,0d0h,030h,0b0h,070h,0f0h,008h,088h,048h,0c8h,028h,0a8h,068h,0e8h	; d25d  ..P.0.p...H.(.h.
	defb 018h,098h,058h,0d8h,038h,0b8h,078h,0f8h,004h,084h,044h,0c4h,024h,0a4h,064h,0e4h	; d26d  ..X.8.x...D.$.d.
	defb 014h,094h,054h,0d4h,034h,0b4h,074h,0f4h,00ch,08ch,04ch,0cch,02ch,0ach,06ch,0ech	; d27d  ..T.4.t...L.,.l.
	defb 01ch,09ch,05ch,0dch,03ch,0bch,07ch,0fch,002h,082h,042h,0c2h,022h,0a2h,062h,0e2h	; d28d  ..\.<.|...B.".b.
	defb 012h,092h,052h,0d2h,032h,0b2h,072h,0f2h,00ah,08ah,04ah,0cah,02ah,0aah,06ah,0eah	; d29d  ..R.2.r...J.*.j.
	defb 01ah,09ah,05ah,0dah,03ah,0bah,07ah,0fah,006h,086h,046h,0c6h,026h,0a6h,066h,0e6h	; d2ad  ..Z.:.z...F.&.f.
	defb 016h,096h,056h,0d6h,036h,0b6h,076h,0f6h,00eh,08eh,04eh,0ceh,02eh,0aeh,06eh,0eeh	; d2bd  ..V.6.v...N...n.
	defb 01eh,09eh,05eh,0deh,03eh,0beh,07eh,0feh,001h,081h,041h,0c1h,021h,0a1h,061h,0e1h	; d2cd  ..^.>.~...A.!.a.
	defb 011h,091h,051h,0d1h,031h,0b1h,071h,0f1h,009h,089h,049h,0c9h,029h,0a9h,069h,0e9h	; d2dd  ..Q.1.q...I.).i.
	defb 019h,099h,059h,0d9h,039h,0b9h,079h,0f9h,005h,085h,045h,0c5h,025h,0a5h,065h,0e5h	; d2ed  ..Y.9.y...E.%.e.
	defb 015h,095h,055h,0d5h	; d2fd
