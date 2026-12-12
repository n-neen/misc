    !backupx    =   $0b1c
    !backupy    =   $0b1e



org $828b71
    jsr warphijack
    nop



org $82e767
hijack: {
    jsr slopulator
    ;this is about as late as possible anything in a door transition can be
    ;this is right at the point where game state is changed back to 'main gameplay' (8)
}

org $82f800
warphijack: {
    phb
    
    phk
    plb
    
    
    lda $8b
         ;L     R      B     st          ;if button combo then
    cmp #($0020|$0010|$8000|$1000)
    bne +
    
    lda !backupx                        ;restore samus x backup
    sta $0af6
    
    lda !backupy                        ;restore samus y backup
    sta $0afa
    +
    
    plb
    JSL $8485B4                         ;the thing we overwrote
    rts
}


slopulator: {
    sta $0998                   ;the thing we overwrote
    
    phy                         ;registers we clobber
    phx
    phb
    
    lda $07b9                   ;x = level data size
    ;asl
    ;inc a
    tax
    inx
    
    pea $7f7f                   ;db = $7f
    plb
    plb
    
    sep #$20                    ;8-bit A
    
    .loop:
    
    lda $0000,x                 ;entry in level data array
    and #$f0
    cmp #$80
    beq .changetype             ;if 8 (solid), change type/subtype
    
    .typereturn:
    
    dex                         ;x=x-2
    dex
    
    bpl .loop                   ;if x hasn't underflowed, loop
    
    plb
    plx
    ply
    
    rep #$30
    
    phk
    plb
    
    lda $0af6
    sta !backupx        ;back up samus x
    
    lda $0afa
    sta !backupy        ;back up samus y
    
    rts
    
    .changetype: {
        lda $0000,x             ;in level data array
        and #$0f
        ora #$10
        sta $0000,x
        
        phx
        
        rep #$20
        txa
        lsr                     ;a=x/2
        dec
        tax
        sep #$20
        
        ;lda $6402,x
        ;and #$70
        ;ora #$13
        lda #$13
        sta $6402,x             ;in subtype (bts) array
        
        plx
        
        bra slopulator_typereturn
    }
}