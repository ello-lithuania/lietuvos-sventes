(ns lietuvos-sventes.core-test
  (:require [clojure.test :refer [deftest is]]
            [lietuvos-sventes.core :as s])
  (:import (java.time LocalDate)))

(deftest easter-test
  (is (= "2027-03-28" (str (s/easter 2027))))
  (is (= "2038-04-25" (str (s/easter 2038)))))

(deftest holidays-2027
  (is (= ["2027-01-01" "2027-02-16" "2027-03-11" "2027-03-28" "2027-03-29" "2027-05-01" "2027-05-02" "2027-06-06" "2027-06-24" "2027-07-06" "2027-08-15" "2027-11-01" "2027-11-02" "2027-12-24" "2027-12-25" "2027-12-26"] (map (comp str :date) (s/holidays 2027)))))

(deftest rules-and-working-days
  (is (= "2027-04-24" (str (s/date-of "04-SAL" 2027))))
  (is (= "2027-05-21" (str (s/date-of "05-FR3" 2027))))
  (is (= "2027-02-09" (str (s/date-of "E-47" 2027))))
  (is (not (s/working-day? (LocalDate/of 2027 3 29))))
  (is (s/working-day? (LocalDate/of 2027 3 30)))
  (is (= 252 (s/working-days (LocalDate/of 2027 1 1) (LocalDate/of 2027 12 31))))
  (is (= "2028-01-01" (str (:date (s/next-holiday (LocalDate/of 2027 12 27))))))
  (is (= 124 (count s/days))))
