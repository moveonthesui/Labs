module profile_day1::profile{

use sui::object::UID;
use sui::transfer;
use sui::tx_context::TxContext;

public struct Profile has key, store {

    id : UID,
    name : vector<u8>,

}

public struct AdminCap has key , store {

    id : UID,

}

public entry fun create (name: vector<u8>, ctx: &mut TxContext ){
    let p = Profile {
        id: object::new(ctx),
        name
    };

    let cap = AdminCap {
        id: object::new(ctx),
    };

    transfer::public_transfer(p, tx_context::sender(ctx));
    transfer::public_transfer(cap, tx_context::sender(ctx));
}


public entry fun rename( p: &mut Profile, name: vector<u8>){

    p.name = name;
}

public entry fun rename_with_cap(cap: &AdminCap, p: &mut Profile, name: vector<u8>){

    p.name = name;
}

}