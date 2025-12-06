module move_gas_optimization::A_hero_with_bag_as_dynamic_field_vector {
    use sui::tx_context::TxContext;
    use sui::object::UID;
    use sui::object;
    use sui::transfer;
    use sui::dynamic_field;
    use sui::bag;
    use std::vector;

    // Hero with an added 200-item accessories_vector
    public struct Hero has key, store {
        id: UID,
        accessories_vector: vector<u64>,
    }

    public struct Sword has key, store { id: UID, strength: u64 }
    public struct Shield has key, store { id: UID, strength: u64 }
    public struct Hat   has key, store { id: UID, strength: u64 }

    //
    // CREATE 10 heroes, each with:
    //  - a 200-item accessories_vector
    //  - a bag as a dynamic field
    //  - 3 accessories in the bag
    //
    public entry fun create_heroes_with_vector_and_bag_in_dynamic_field(
        ctx: &mut TxContext
    ) {
        let mut i = 0;
        while (i < 10) {
            // Create hero with empty vector
            let mut hero = Hero {
                id: object::new(ctx),
                accessories_vector: vector::empty(),
            };

            // Fill vector with 200 items
            let mut j = 0;
            while (j < 200) {
                vector::push_back(&mut hero.accessories_vector, j);
                j = j + 1;
            };

            // Create bag
            let mut bag_object = bag::new(ctx);

            // Accessories
            let sword  = Sword  { id: object::new(ctx), strength: 0 };
            let shield = Shield { id: object::new(ctx), strength: 0 };
            let hat    = Hat    { id: object::new(ctx), strength: 0 };

            // Add accessories to bag
            bag::add(&mut bag_object, 0, sword);
            bag::add(&mut bag_object, 1, shield);
            bag::add(&mut bag_object, 2, hat);

            // Attach bag as dynamic field
            dynamic_field::add(&mut hero.id, b"bag", bag_object);

            // Transfer hero to sender
            transfer::transfer(hero, tx_context::sender(ctx));

            i = i + 1;
        };
    }

    //
    // ACCESS: 1000 iterations of reading the bag contents
    //
    public entry fun access_hero_with_vector_and_bag_in_dynamic_field(
        hero_obj_ref: &mut Hero
    ) {
        let mut i = 0;
        while (i < 1000) {
            let bag_ref: &mut bag::Bag =
                dynamic_field::borrow_mut(&mut hero_obj_ref.id, b"bag");

            let _sword:  &mut Sword  = bag::borrow_mut(bag_ref, 0);
            let _shield: &mut Shield = bag::borrow_mut(bag_ref, 1);
            let _hat:    &mut Hat    = bag::borrow_mut(bag_ref, 2);

            i = i + 1;
        };
    }

    //
    // UPDATE: 1000 iterations of bumping strengths
    //
    public entry fun update_hero_with_vector_and_bag_in_dynamic_field(
        hero_obj_ref: &mut Hero
    ) {
        let mut i = 0;
        while (i < 1000) {
            let bag_ref: &mut bag::Bag =
                dynamic_field::borrow_mut(&mut hero_obj_ref.id, b"bag");

            let sword: &mut Sword = bag::borrow_mut(bag_ref, 0);
            sword.strength = sword.strength + 10;

            let shield: &mut Shield = bag::borrow_mut(bag_ref, 1);
            shield.strength = shield.strength + 10;

            let hat: &mut Hat = bag::borrow_mut(bag_ref, 2);
            hat.strength = hat.strength + 10;

            i = i + 1;
        };
    }

        // ================================
    // DELETE HERO + BAG (VECTOR VERSION)
    // ================================
    public entry fun delete_hero_with_vector_and_bag_in_dynamic_field(mut hero: Hero) {
        // 1. Borrow the bag
        let bag_ref: &mut bag::Bag =
            dynamic_field::borrow_mut(&mut hero.id, b"bag");

        // 2. Remove and delete accessories
        let Sword { id: sword_id, strength: _ } = bag::remove(bag_ref, 0);
        object::delete(sword_id);

        let Shield { id: shield_id, strength: _ } = bag::remove(bag_ref, 1);
        object::delete(shield_id);

        let Hat { id: hat_id, strength: _ } = bag::remove(bag_ref, 2);
        object::delete(hat_id);

        // 3. Remove and destroy the bag DF
        bag::destroy_empty(dynamic_field::remove(&mut hero.id, b"bag"));

        // 4. Delete the Hero itself (vector ignored; move drops vector)
        let Hero { id: hero_id, accessories_vector: _ } = hero;
        object::delete(hero_id);
    }

}

