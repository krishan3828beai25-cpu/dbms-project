-- FINTRACK DBMS PROJECT - SOURCE SQL
-- Extracted from the uploaded PDF: dbms phase codes(1).pdf
-- The original PDF contains PostgreSQL-style table/metadata SQL and
-- MySQL-style procedures, functions, triggers, and DELIMITER commands.
-- These sections are preserved as provided; select the matching DBMS
-- or adapt the syntax before executing the complete script.

CREATE TABLE users (
    user_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    phone VARCHAR(25),
    password_hash VARCHAR(255) NOT NULL,
    date_joined DATE NOT NULL DEFAULT CURRENT_DATE,
    user_status VARCHAR(10) NOT NULL
        CHECK (user_status IN ('Active','Inactive'))
);
CREATE TABLE categories (
    category_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    category_type VARCHAR(10) NOT NULL
        CHECK (category_type IN ('Income','Expense')),
    description VARCHAR(500),
    category_status VARCHAR(10) NOT NULL
        CHECK (category_status IN ('Active','Inactive')),
    UNIQUE (category_type, category_name)
);
CREATE TABLE financial_accounts (
    account_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(user_id),
    account_name VARCHAR(100) NOT NULL,
    account_type VARCHAR(20) NOT NULL
        CHECK (account_type IN ('Cash','Bank','Credit Card','Wallet')),
    opening_balance DECIMAL(15,2) NOT NULL CHECK (opening_balance >= 0),
    current_balance DECIMAL(15,2) NOT NULL CHECK (current_balance >= 0),
    currency CHAR(3) NOT NULL,
    account_status VARCHAR(10) NOT NULL
        CHECK (account_status IN ('Active','Inactive','Closed'))
);
CREATE TABLE transactions (
    transaction_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(user_id),
    account_id BIGINT NOT NULL REFERENCES financial_accounts(account_id),
    category_id BIGINT NOT NULL REFERENCES categories(category_id),
    transaction_date DATE NOT NULL,
    amount DECIMAL(15,2) NOT NULL CHECK (amount > 0),
    transaction_type VARCHAR(10) NOT NULL
        CHECK (transaction_type IN ('Income','Expense')),
    description VARCHAR(500),
    payment_mode VARCHAR(30),
    transaction_status VARCHAR(12) NOT NULL
        CHECK (transaction_status IN ('Completed','Pending','Cancelled'))
);
CREATE TABLE budgets (
    budget_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(user_id),
    category_id BIGINT REFERENCES categories(category_id) ON DELETE SET NULL,
    budget_name VARCHAR(100) NOT NULL,
    budget_limit DECIMAL(15,2) NOT NULL CHECK (budget_limit >= 0),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL CHECK (end_date >= start_date),
    budget_status VARCHAR(12) NOT NULL
        CHECK (budget_status IN ('Active','Completed','Expired','Cancelled'))
);
CREATE TABLE savings_goals (
    goal_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(user_id),
    goal_name VARCHAR(120) NOT NULL,
    target_amount DECIMAL(15,2) NOT NULL CHECK (target_amount > 0),
    current_amount DECIMAL(15,2) NOT NULL CHECK (current_amount >= 0),
    target_date DATE NOT NULL,
    goal_status VARCHAR(12) NOT NULL
        CHECK (goal_status IN ('Active','Completed','Cancelled'))
);
CREATE TABLE goal_contributions (
    contribution_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    goal_id BIGINT NOT NULL REFERENCES savings_goals(goal_id),
    user_id BIGINT NOT NULL REFERENCES users(user_id),
    contribution_date DATE NOT NULL,
    amount DECIMAL(15,2) NOT NULL CHECK (amount > 0),
    notes VARCHAR(500)
);
CREATE TABLE recurring_transactions (
    recurring_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(user_id),
    account_id BIGINT NOT NULL REFERENCES financial_accounts(account_id),
    category_id BIGINT NOT NULL REFERENCES categories(category_id),
    recurring_name VARCHAR(120) NOT NULL,
    amount DECIMAL(15,2) NOT NULL CHECK (amount > 0),
    frequency VARCHAR(10) NOT NULL
        CHECK (frequency IN ('Daily','Weekly','Monthly','Yearly')),
    start_date DATE NOT NULL,
    next_due_date DATE NOT NULL,
    end_date DATE,
    recurring_status VARCHAR(10) NOT NULL
        CHECK (recurring_status IN ('Active','Paused','Ended')),
    CHECK (end_date IS NULL OR end_date >= start_date)
);
CREATE TABLE notifications (
    notification_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(user_id),
    notification_type VARCHAR(40) NOT NULL,
    message VARCHAR(1000) NOT NULL,
    notification_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    notification_status VARCHAR(10) NOT NULL
        CHECK (notification_status IN ('New','Read','Archived'))
);
INSERT INTO users
(full_name, email, phone, password_hash, date_joined, user_status)
VALUES
('Krishan Garg','krishan@example.com','9876543210','HASH_001','2026-10-01','Active'),
('Aman Sharma','aman@example.com','9876501234','HASH_002','2026-10-03','Active');
INSERT INTO categories
(category_name, category_type, description, category_status)
VALUES
('Food','Expense','Meals and food purchases','Active'),
('Transport','Expense','Travel and transport','Active'),
('Pocket Money','Income','Student pocket money','Active');
INSERT INTO financial_accounts
(user_id, account_name, account_type, opening_balance, current_balance, currency, account_status)
VALUES
(1,'Main Wallet','Wallet',5000.00,4100.00,'INR','Active'),
(2,'Savings Bank','Bank',10000.00,10000.00,'INR','Active');
INSERT INTO transactions
(user_id, account_id, category_id, transaction_date, amount, transaction_type,
 description, payment_mode, transaction_status)
VALUES
(1,1,1,'2026-11-01',300.00,'Expense','Lunch','UPI','Completed'),
(1,1,2,'2026-11-02',150.00,'Expense','Auto fare','UPI','Completed'),
(1,1,3,'2026-11-03',1000.00,'Income','Monthly pocket money','Bank Transfer','Completed');
INSERT INTO budgets
(user_id, category_id, budget_name, budget_limit, start_date, end_date, budget_status)
VALUES
(1,1,'Food Monthly Budget',3000.00,'2026-11-01','2026-11-30','Active'),
(1,NULL,'Overall Monthly Budget',5000.00,'2026-11-01','2026-11-30','Active');
INSERT INTO savings_goals
(user_id, goal_name, target_amount, current_amount, target_date, goal_status)
VALUES
(1,'New Headphones',8000.00,2500.00,'2027-02-01','Active');
INSERT INTO goal_contributions
(goal_id, user_id, contribution_date, amount, notes)
VALUES
(1,1,'2026-11-05',500.00,'November saving'),
(1,1,'2026-11-10',1000.00,'Festival saving');
INSERT INTO recurring_transactions
(user_id, account_id, category_id, recurring_name, amount, frequency,
 start_date, next_due_date, end_date, recurring_status)
VALUES
(1,1,2,'Monthly Bus Pass',800.00,'Monthly',
 '2026-11-01','2026-12-01',NULL,'Active');
INSERT INTO notifications
(user_id, notification_type, message, notification_date, is_read, notification_status)
VALUES
(1,'Budget Alert','Food budget is approaching its limit','2026-11-12 10:00:00',FALSE,'New'),
(1,'Saving Reminder','Add money to your headphone goal','2026-11-13 09:00:00',TRUE,'Read');
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;
SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'public'
ORDER BY table_name, ordinal_position;
SELECT
    tc.table_name,
    kcu.column_name,
    ccu.table_name AS referenced_table,
    ccu.column_name AS referenced_column
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
  ON tc.constraint_name = kcu.constraint_name
 AND tc.table_schema = kcu.table_schema
JOIN information_schema.constraint_column_usage AS ccu
  ON ccu.constraint_name = tc.constraint_name
 AND ccu.table_schema = tc.table_schema
WHERE tc.constraint_type = 'FOREIGN KEY'
  AND tc.table_schema = 'public'
ORDER BY tc.table_name, kcu.column_name;
SELECT
    t.transaction_id,
    u.full_name,
    a.account_name,
    c.category_name,
    t.amount,
    t.transaction_type,
    t.transaction_date
FROM transactions t
JOIN users u ON u.user_id = t.user_id
JOIN financial_accounts a ON a.account_id = t.account_id
JOIN categories c ON c.category_id = t.category_id
ORDER BY t.transaction_date;
SELECT
    g.goal_name,
    g.target_amount,
    gc.contribution_date,
    gc.amount,
    gc.notes
FROM savings_goals g
JOIN goal_contributions gc
  ON gc.goal_id = g.goal_id
ORDER BY gc.contribution_date;
SELECT
    r.recurring_name,
    a.account_name,
    c.category_name,
    r.amount,
    r.frequency,
    r.next_due_date
FROM recurring_transactions r
JOIN financial_accounts a ON a.account_id = r.account_id
JOIN categories c ON c.category_id = r.category_id;
CREATE TABLE IF NOT EXISTS fintrack_report_log (
   report_id BIGINT PRIMARY KEY AUTO_INCREMENT,
   user_id BIGINT NOT NULL,
   report_type VARCHAR(40) NOT NULL,
   report_period VARCHAR(20) NOT NULL,
   detail VARCHAR(255) NOT NULL,
   total_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
   generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
DELIMITER $$
CREATE PROCEDURE sp_cursor_monthly_category_report(
 IN p_user_id BIGINT, IN p_month DATE)
BEGIN
 DECLARE v_done INT DEFAULT 0;
 DECLARE v_category_id BIGINT;
 DECLARE v_category_name VARCHAR(100);
 DECLARE v_total DECIMAL(12,2);
 DECLARE cur_category CURSOR FOR
  SELECT c.category_id,c.category_name,SUM(t.amount)
  FROM categories c JOIN transactions t ON t.category_id=c.category_id
  WHERE t.user_id=p_user_id AND t.transaction_type='Expense'
   AND t.transaction_status='Completed'
   AND t.transaction_date>=DATE_FORMAT(p_month,'%Y-%m-01')
   AND t.transaction_date<DATE_ADD(DATE_FORMAT(p_month,'%Y-%m-01'),INTERVAL 1 MONTH)
  GROUP BY c.category_id,c.category_name ORDER BY c.category_name;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN ROLLBACK; RESIGNAL; END;
 IF p_user_id IS NULL OR p_month IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='User and month are required';
 END IF;
 START TRANSACTION;
 OPEN cur_category;
 category_loop: LOOP
  FETCH cur_category INTO v_category_id,v_category_name,v_total;
  IF v_done=1 THEN LEAVE category_loop; END IF;
  INSERT INTO fintrack_report_log
   (user_id,report_type,report_period,detail,total_amount)
  VALUES(p_user_id,'MONTHLY_CATEGORY_EXPENSE',
   DATE_FORMAT(p_month,'%Y-%m'),CONCAT('Category: ',v_category_name),v_total);
 END LOOP;
 CLOSE cur_category;
 COMMIT;
 SELECT report_period,detail,total_amount,generated_at
 FROM fintrack_report_log WHERE user_id=p_user_id
  AND report_type='MONTHLY_CATEGORY_EXPENSE'
  AND report_period=DATE_FORMAT(p_month,'%Y-%m')
 ORDER BY report_id DESC;
END$$
DELIMITER ;
CALL sp_cursor_monthly_category_report(1,'2026-11-01');
DELIMITER $$
CREATE PROCEDURE sp_cursor_budget_monitor(
 IN p_user_id BIGINT, IN p_as_of DATE, IN p_alert_percent DECIMAL(5,2))
BEGIN
 DECLARE v_done INT DEFAULT 0;
 DECLARE v_budget_id BIGINT;
 DECLARE v_name VARCHAR(120);
 DECLARE v_limit DECIMAL(12,2);
 DECLARE v_spent DECIMAL(12,2);
 DECLARE v_category_id BIGINT;
 DECLARE cur_budget CURSOR FOR
  SELECT budget_id,budget_name,budget_limit,category_id FROM budgets
  WHERE user_id=p_user_id AND budget_status='Active'
   AND start_date<=p_as_of AND end_date>=p_as_of;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN ROLLBACK; RESIGNAL; END;
 IF p_user_id IS NULL OR p_as_of IS NULL OR
    p_alert_percent IS NULL OR p_alert_percent<=0 OR p_alert_percent>100 THEN
  SIGNAL SQLSTATE '45000'
   SET MESSAGE_TEXT='Alert percentage must be greater than 0 and at most 100';
 END IF;
 START TRANSACTION;
 OPEN cur_budget;
 budget_loop: LOOP
  FETCH cur_budget INTO v_budget_id,v_name,v_limit,v_category_id;
  IF v_done=1 THEN LEAVE budget_loop; END IF;
  SELECT COALESCE(SUM(amount),0) INTO v_spent
  FROM transactions
  WHERE user_id=p_user_id AND transaction_type='Expense'
   AND transaction_status='Completed'
   AND transaction_date BETWEEN
    (SELECT start_date FROM budgets WHERE budget_id=v_budget_id) AND p_as_of
   AND (v_category_id IS NULL OR category_id=v_category_id);
  IF v_limit>0 AND (v_spent/v_limit)*100>=p_alert_percent THEN
   INSERT INTO notifications
    (user_id,notification_type,message,notification_date,is_read,notification_status)
   VALUES(p_user_id,'BUDGET_ALERT',
    CONCAT('Budget "',v_name,'" has used ',
      ROUND((v_spent/v_limit)*100,2),'% of its limit.'),
    p_as_of,0,'New');
  END IF;
 END LOOP;
 CLOSE cur_budget;
 COMMIT;
 SELECT notification_type,message,notification_date FROM notifications
 WHERE user_id=p_user_id AND notification_type='BUDGET_ALERT'
  AND notification_date=p_as_of ORDER BY notification_id DESC;
END$$
DELIMITER ;
CALL sp_cursor_budget_monitor(1,'2026-11-30',80.00);
DELIMITER $$
CREATE PROCEDURE sp_add_transaction(
 IN p_user_id BIGINT, IN p_account_id BIGINT, IN p_category_id BIGINT,
 IN p_date DATE, IN p_amount DECIMAL(12,2), IN p_type VARCHAR(10),
 IN p_description VARCHAR(255), OUT p_new_transaction_id BIGINT)
BEGIN
 DECLARE v_owner BIGINT DEFAULT NULL;
 DECLARE v_category_type VARCHAR(20) DEFAULT NULL;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN ROLLBACK; RESIGNAL; END;
 SET p_new_transaction_id=NULL;
 IF p_amount IS NULL OR p_amount<=0 OR p_type NOT IN ('Income','Expense')
    OR p_date IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid transaction date, amount or type';
 END IF;
 SELECT user_id INTO v_owner FROM financial_accounts
  WHERE account_id=p_account_id;
 IF v_owner IS NULL OR v_owner<>p_user_id THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Account does not belong to user';
 END IF;
 SELECT category_type INTO v_category_type FROM categories
  WHERE category_id=p_category_id;
 IF v_category_type IS NULL OR v_category_type<>p_type THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Category type must match transaction type';
 END IF;
 START TRANSACTION;
 INSERT INTO transactions(user_id,account_id,category_id,transaction_date,
  amount,transaction_type,description,transaction_status)
 VALUES(p_user_id,p_account_id,p_category_id,p_date,p_amount,p_type,p_description,'Completed');
 SET p_new_transaction_id=LAST_INSERT_ID();
 COMMIT;
END$$
DELIMITER ;
CALL sp_add_transaction(1,10,2,'2026-11-15',650.00,
 'Expense','Groceries',@new_id);
SELECT @new_id AS new_transaction_id;
DELIMITER $$
CREATE PROCEDURE sp_add_goal_contribution(
 IN p_user_id BIGINT, IN p_goal_id BIGINT, IN p_amount DECIMAL(12,2),
 IN p_contribution_date DATE, IN p_notes VARCHAR(255),
 OUT p_contribution_id BIGINT)
BEGIN
 DECLARE v_owner BIGINT DEFAULT NULL;
 DECLARE v_status VARCHAR(20) DEFAULT NULL;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN ROLLBACK; RESIGNAL; END;
 SET p_contribution_id=NULL;
 IF p_amount IS NULL OR p_amount<=0 OR p_contribution_date IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Contribution amount and date must be valid';
 END IF;
 SELECT user_id,goal_status INTO v_owner,v_status
 FROM savings_goals WHERE goal_id=p_goal_id FOR UPDATE;
 IF v_owner IS NULL OR v_owner<>p_user_id THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Goal does not belong to user';
 END IF;
 IF v_status<>'Active' THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Only active goals accept contributions';
 END IF;
 START TRANSACTION;
 INSERT INTO goal_contributions(goal_id,user_id,contribution_date,amount,notes)
 VALUES(p_goal_id,p_user_id,p_contribution_date,p_amount,p_notes);
 SET p_contribution_id=LAST_INSERT_ID();
 UPDATE savings_goals SET current_amount=current_amount+p_amount,
  goal_status=CASE WHEN current_amount+p_amount>=target_amount
   THEN 'Completed' ELSE 'Active' END
 WHERE goal_id=p_goal_id;
 COMMIT;
END$$
DELIMITER ;
CALL sp_add_goal_contribution(1,3,500.00,'2026-11-20',
 'Monthly savings',@new_contribution_id);
SELECT @new_contribution_id;
SELECT goal_name,target_amount,current_amount,goal_status
FROM savings_goals WHERE goal_id=3;
DELIMITER $$
CREATE FUNCTION fn_budget_used(
 p_user_id BIGINT,p_budget_id BIGINT,p_as_of DATE)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
 DECLARE v_total DECIMAL(12,2) DEFAULT 0.00;
 DECLARE v_start DATE;
 DECLARE v_end DATE;
 DECLARE v_category_id BIGINT;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN RETURN NULL; END;
 IF p_user_id IS NULL OR p_budget_id IS NULL OR p_as_of IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='User, budget and date are required';
 END IF;
 SELECT start_date,end_date,category_id INTO v_start,v_end,v_category_id
 FROM budgets WHERE budget_id=p_budget_id AND user_id=p_user_id;
 SELECT COALESCE(SUM(amount),0.00) INTO v_total FROM transactions
 WHERE user_id=p_user_id AND transaction_type='Expense'
  AND transaction_status='Completed'
  AND transaction_date BETWEEN v_start AND LEAST(v_end,p_as_of)
  AND (v_category_id IS NULL OR category_id=v_category_id);
 RETURN v_total;
END$$
DELIMITER ;
SELECT fn_budget_used(1,5,'2026-11-30') AS budget_used;
SELECT budget_name,budget_limit,
 fn_budget_used(user_id,budget_id,'2026-11-30') AS amount_used
FROM budgets WHERE user_id=1;
DELIMITER $$
CREATE FUNCTION fn_goal_progress_percent(p_user_id BIGINT,p_goal_id BIGINT)
RETURNS DECIMAL(6,2)
READS SQL DATA
BEGIN
 DECLARE v_target DECIMAL(12,2);
 DECLARE v_current DECIMAL(12,2);
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN RETURN NULL; END;
 IF p_user_id IS NULL OR p_goal_id IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='User and goal IDs are required';
 END IF;
 SELECT target_amount,current_amount INTO v_target,v_current
 FROM savings_goals WHERE goal_id=p_goal_id AND user_id=p_user_id;
 IF v_target IS NULL OR v_target<=0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Goal not found or target is invalid';
 END IF;
 RETURN ROUND((v_current/v_target)*100,2);
END$$
DELIMITER ;
SELECT fn_goal_progress_percent(1,3) AS progress_percent;
SELECT goal_name,fn_goal_progress_percent(user_id,goal_id) AS progress_percent
FROM savings_goals WHERE user_id=1;
DELIMITER $$
CREATE TRIGGER trg_validate_transaction_before_insert
BEFORE INSERT ON transactions
FOR EACH ROW
BEGIN
 DECLARE v_owner BIGINT DEFAULT NULL;
 DECLARE v_category_type VARCHAR(20) DEFAULT NULL;
 IF NEW.amount IS NULL OR NEW.amount<=0 THEN
  SIGNAL SQLSTATE '45000'
   SET MESSAGE_TEXT='Transaction amount must be greater than zero';
 END IF;
 IF NEW.transaction_type NOT IN ('Income','Expense') THEN
  SIGNAL SQLSTATE '45000'
   SET MESSAGE_TEXT='Transaction type must be Income or Expense';
 END IF;
 SELECT user_id INTO v_owner FROM financial_accounts
  WHERE account_id=NEW.account_id;
 IF v_owner IS NULL OR v_owner<>NEW.user_id THEN
  SIGNAL SQLSTATE '45000'
   SET MESSAGE_TEXT='Account must belong to transaction user';
 END IF;
 SELECT category_type INTO v_category_type FROM categories
  WHERE category_id=NEW.category_id;
 IF v_category_type IS NULL OR v_category_type<>NEW.transaction_type THEN
  SIGNAL SQLSTATE '45000'
   SET MESSAGE_TEXT='Category type must match transaction type';
 END IF;
END$$
DELIMITER ;
-- Valid insert: IDs and category type must match.
INSERT INTO transactions(user_id,account_id,category_id,transaction_date,
 amount,transaction_type,description,transaction_status)
VALUES(1,10,2,'2026-11-21',250.00,'Expense','Transport','Completed');
-- Invalid insert: must be rejected with SQLSTATE 45000.
INSERT INTO transactions(user_id,account_id,category_id,transaction_date,
 amount,transaction_type,description,transaction_status)
VALUES(1,10,2,'2026-11-21',-50.00,'Expense','Bad amount','Completed');
DELIMITER $$
CREATE TRIGGER trg_update_account_balance_after_insert
AFTER INSERT ON transactions
FOR EACH ROW
BEGIN
 IF NEW.transaction_status='Completed' THEN
  IF NEW.transaction_type='Income' THEN
   UPDATE financial_accounts
    SET current_balance=current_balance+NEW.amount
    WHERE account_id=NEW.account_id AND user_id=NEW.user_id;
  ELSEIF NEW.transaction_type='Expense' THEN
   UPDATE financial_accounts
    SET current_balance=current_balance-NEW.amount
    WHERE account_id=NEW.account_id AND user_id=NEW.user_id;
  END IF;
 END IF;
END$$
DELIMITER ;
-- Assume account 10 has a current balance of 2,000.00.
CALL sp_add_transaction(1,10,2,'2026-11-22',250.00,
 'Expense','Stationery',@tid);
SELECT account_id,current_balance
FROM financial_accounts WHERE account_id=10;
-- Create the support table, then create all 8 programs.
-- Ensure sample IDs exist and category types match.
CALL sp_cursor_monthly_category_report(1,'2026-11-01');
CALL sp_cursor_budget_monitor(1,'2026-11-30',80.00);
CALL sp_add_transaction(1,10,2,'2026-11-15',650.00,
 'Expense','Groceries',@tid);
SELECT @tid;
CALL sp_add_goal_contribution(1,3,500.00,'2026-11-20',
 'Monthly savings',@cid);
SELECT @cid;
SELECT fn_budget_used(1,5,'2026-11-30');
SELECT fn_goal_progress_percent(1,3);
-- Try an INSERT with a negative amount to demonstrate trigger rejection.
