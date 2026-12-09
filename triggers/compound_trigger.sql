-- При добавлении строки заказа, удалении строки заказа или изменении цены или количества по строке заказа должна изменяться сумма заказа (orders.amount).
CREATE OR REPLACE TRIGGER trg_change_amount
  FOR INSERT OR DELETE OR UPDATE OF price, qty ON orders_detail
  COMPOUND TRIGGER
    v_id_order  NUMBER;
    v_discount  NUMBER;
   
  BEFORE EACH ROW IS
  BEGIN
    CASE WHEN INSERTING OR UPDATING THEN	
      v_id_order := :new.id_order ;   
     
    SELECT discount	
      INTO v_discount
      FROM orders
     WHERE id = :new.id_order;
     
    :new.str_sum := calc_str_sum(:new.price, :new.qty, v_discount); 	     
         
    WHEN DELETING THEN	    
      v_id_order := :old.id_order;       
    END CASE;
   
  END BEFORE EACH ROW; 
  
 
  AFTER STATEMENT IS 	
  BEGIN 
	      
    UPDATE orders SET amount = ( SELECT sum(od.str_sum)
    							   FROM orders_detail od
                                  WHERE id_order = v_id_order ) 
     WHERE id = v_id_order;    
  END AFTER STATEMENT;    
END;
/
