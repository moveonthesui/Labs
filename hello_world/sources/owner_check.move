module owner_check::owner_check;


use std::string::String;
use sui::object::{UID, ID};
use sui::transfer;
use sui::tx_context::TxContext;
use sui::event::emit;

const E_NOT_OWNER :u64 = 0;

public struct Greeting has store, key {
    id : UID,
    text: String,
    owner: address,
}


public struct TextUpdated  has copy , drop {

    greeting_id : ID,
    owner : address,
    new_text : String,

}


public entry fun new(text: String, ctx: &mut TxContext){

    let g = Greeting {
        id: object::new(ctx),
        text: text,
        owner: tx_context::sender(ctx)
    };
    transfer::public_transfer(g,tx_context::sender(ctx) );

}

public entry fun set_text(g : &mut Greeting, text: String,  ctx: &TxContext){
    let owner =  tx_context::sender(ctx);
    if (owner != g.owner ) abort E_NOT_OWNER;
    g.text = text;
    emit(TextUpdated {
        greeting_id : object::id(g),
        owner : owner,
        new_text : g.text,
    });

}