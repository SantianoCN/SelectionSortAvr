
.set ARR_SIZE = 10
//.set BIT_DEPTH = 4

.dseg
arr: .BYTE ARR_SIZE * 4

.cseg
reset:
	rjmp main

main:
	ldi XH, high(arr) // старшие 8 бит адреса указателя
	ldi XL, low(arr)  // младшие 8 бит адреса указаетля

	ldi r24, 0x00
	ldi r25, 0x00 
	ldi r23, ARR_SIZE

	ldi r16, 0x01

//init_loop:			// инициализация массива
	//st X+, r23
	//st X+, r16
	//st X+, r16
	//st X+, r16

	//subi r23, 1
	//brne init_loop

ldi XH, high(arr)
ldi XL, low(arr)

outer_loop:
	cpi r24, ARR_SIZE	// compare imidiate, сравниваем счетчик итераций с размером массива
	brge outer_exit

	mov ZH, XH	// инициализация указателя на минимальное значение (arr[0])
	mov ZL, XL

	mov YH, XH	// копируем указатель внешнего цикла в указатель внутреннего
	mov YL, XL
	
	mov r25, r24	
	inc r25
	adiw YL, 4
	inner_loop:
		cpi r25, ARR_SIZE	// compare immediate, сравниваем счетчик итераций с размером массива
		brge inner_exit

		//ld r26, Z	// чтение минимального элемента
		//ld r27, Y	// чтение значения по текущему указателю

		mov r20, ZH		// сохраняем минимальный элемент
		mov r21, ZL

		ldi r23, 4		// счетчик

		mov r18, YH		// сохраняем указатель на первый байт числа
		mov r19, YL

		movw r0, ZL
		
		check_element:		// побайтовое сравнение минимального и текущего элементов
			ld r16, Y+
			ld r17, Z+
    
			cp r16, r17		
			brlo update_min	// если Y < Z

			cp r16, r17
			breq next_byte

			movw r20, r0
			
			rjmp next_byte

			update_min:
			mov r20, r19		// обновляем указатель на минимальный элемент указателем первого байта текущего элемента
			mov r21, r18		// через доп регистры, чтобы не менять Z

			next_byte:
			subi r23, 1
			brne check_element

		mov ZH, r21		// устанавливаем минимальный элемент
		mov ZL, r20

		inc r25
		rjmp inner_loop

	inner_exit:
	ldi r25, 0x00
	rcall swap_elements
	
	inc r24
	rjmp outer_loop

outer_exit:
	rjmp main

swap_elements:
	mov r21, XH	// сохраняем укзатель на стартовый элемент
	mov r22, XL
	
	ld r16, X+	// считываем 4 байта в регистры
	ld r17, X+
	ld r18, X+
	ld r19, X+

	mov XH, r21
	mov XL, r22

	push ZH		// тут я использовал стек потому что не хватает регистров
	push ZL

	ld r20, Z+
	ld r21, Z+
	ld r22, Z+
	ld r23, Z+

	st X+, r20	
	st X+, r21
	st X+, r22
	st X+, r23

	pop ZL
	pop ZH

	st Z+, r16
	st Z+, r17
	st Z+, r18
	st Z+, r19
	
	ret