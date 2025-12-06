module move_gas_optimization::A_delete_hero_with_bag_in_dynamic_field_vector {
    use sui::dynamic_field;
    use sui::bag;

    // Hero with vector
    public struct Hero has key, store {
        id: UID,
        accessories_vector: vector<u64>
    }

    public struct Sword has key, store { id: UID, strength: u64 }
    public struct Shield has key, store { id: UID, strength: u64 }
    public struct Hat has key, store { id: UID, strength: u64 }

    // ------ Delete accessory helpers ------
    public fun delete_sword(bag_ref: &mut bag::Bag) {
        let Sword { id, strength: _ } = bag::remove(bag_ref, 0);
        object::delete(id);
    }

    public fun delete_shield(bag_ref: &mut bag::Bag) {
        let Shield { id, strength: _ } = bag::remove(bag_ref, 1);
        object::delete(id);
    }

    public fun delete_hat(bag_ref: &mut bag::Bag) {
        let Hat { id, strength: _ } = bag::remove(bag_ref, 2);
        object::delete(id);
    }

    // Delete bag contents
    public fun delete_bag_contents(hero_obj_ref: &mut Hero) {
        let mut bag_ref: &mut bag::Bag =
            dynamic_field::borrow_mut(&mut hero_obj_ref.id, b"bag");

        delete_sword(bag_ref);
        delete_shield(bag_ref);
        delete_hat(bag_ref);
    }

    // ------- MAIN DELETE FUNCTION -------
    public entry fun delete_hero_with_vector_and_bag_in_dynamic_field(mut hero: Hero) {
        // Delete bag contents
        delete_bag_contents(&mut hero);

        // Remove and destroy bag
        bag::destroy_empty(dynamic_field::remove(&mut hero.id, b"bag"));

        // Delete Hero (this also deletes accessories_vector automatically)
        let Hero { id, accessories_vector: _ } = hero;
        object::delete(id);
    }
}
