_Model "IOP97108B"       ; * Specify target model.

%include "common"        ; * Common header built into the assembler.
                         ; * This defines the macros jmp, jc, jz, which
                         ;   expand to jmpr, jcr, jzr, the "raw" instructions,
                         ;   followed by a nop.
                         ; * This is necessary because the architecture requires
                         ;   a nop after jumps. Use the *r instructions only if
                         ;   you have a really good reason to.

%define m_num_p 0
%define m_num_q 1

start:
    ldi 2
    out
    ldi 3
    sta m_num_p
l_4:
    ldi 3
    sta m_num_q
l_6:
    lda m_num_p
    ldb m_num_q
    sub
    jz l_1B
l_B:
    sub
    jz l_1D
    jc l_B
    lda m_num_q
    inc
    inc
    sta m_num_q
    ldi 15
    ldb m_num_q
    sub
    jz l_1B
    jmp l_6
l_1B:
    lda m_num_p
    out
l_1D:
    lda m_num_p
    inc
    jc l_25
    inc
    sta m_num_p
    jmp l_4
l_25:
    hlt
