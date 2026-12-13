(ns lietuvos-sventes.core
  "Lithuanian public holidays (švenčių / nedarbo dienos), memorial days (atmintinos dienos)
  and traditional moveable feasts, with their dates for any year.

  The list with the dates for the coming years is published (in Lithuanian) at
  https://dovanasuvardu.lt/lietuvos-sventes/ – the same data as CSV and JSON (CC BY-SA 4.0):
  https://dovanasuvardu.lt/duomenys/lietuvos-sventes.csv"
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io])
  (:import (java.time DayOfWeek LocalDate)
           (java.time.temporal TemporalAdjusters)))

(set! *warn-on-reflection* true)

(def days
  "Every day of the list: maps with :id :type (:svente, :atmintina, :tradicine) :day-off :rule :name :name-en :legal-act."
  (edn/read-string (slurp (io/resource "lietuvos_sventes/dienos.edn"))))

(defn easter
  "Western (Gregorian) Easter Sunday of a year, as a java.time.LocalDate."
  ^LocalDate [year]
  (let [a (mod year 19) b (quot year 100) c (mod year 100)
        d (quot b 4) e (mod b 4) f (quot (+ b 8) 25) g (quot (+ (- b f) 1) 3)
        h (mod (+ (* 19 a) b (- d) (- g) 15) 30)
        i (quot c 4) k (mod c 4)
        l (mod (- (+ 32 (* 2 e) (* 2 i)) h k) 7)
        m (quot (+ a (* 11 h) (* 22 l)) 451)
        n (+ h l (* -7 m) 114)]
    (LocalDate/of (int year) (int (quot n 31)) (int (inc (mod n 31))))))

(def ^:private weekdays
  {"MO" DayOfWeek/MONDAY "TU" DayOfWeek/TUESDAY "WE" DayOfWeek/WEDNESDAY "TH" DayOfWeek/THURSDAY
   "FR" DayOfWeek/FRIDAY "SA" DayOfWeek/SATURDAY "SU" DayOfWeek/SUNDAY})

(defn date-of
  "The date of a rule (MM-DD, E+N / E-N or MM-XXn) in a year."
  ^LocalDate [^String rule year]
  (cond
    (.startsWith rule "E") (.plusDays (easter year) (Long/parseLong (subs rule 1)))
    (= 5 (count rule)) (LocalDate/of (int year) (Integer/parseInt (subs rule 0 2)) (Integer/parseInt (subs rule 3)))
    :else (let [^DayOfWeek dow (or (weekdays (subs rule 3 5)) (throw (IllegalArgumentException. (str "invalid rule " rule))))
                first-day (LocalDate/of (int year) (Integer/parseInt (subs rule 0 2)) 1)
                n (subs rule 5)]
            (if (= n "L")
              (.with first-day (TemporalAdjusters/lastInMonth dow))
              (.plusWeeks (.with first-day (TemporalAdjusters/firstInMonth dow)) (dec (Long/parseLong n)))))))

(defn occurrences
  "Every day of the list with its :date in a year, sorted by date."
  [year]
  (sort-by :date (map #(assoc % :date (date-of (:rule %) year)) days)))

(defn holidays
  "The public holidays (days off) of a year, sorted by date."
  [year]
  (filter :day-off (occurrences year)))

(defn on
  "The days (holidays, memorial days, feasts) that fall on a LocalDate."
  [^LocalDate date]
  (filter #(= date (:date %)) (occurrences (.getYear date))))

(defn holiday?
  "Whether a LocalDate is a public holiday in Lithuania."
  [date]
  (boolean (some :day-off (on date))))

(defn working-day?
  "Whether a LocalDate is a working day: Monday to Friday and not a public holiday."
  [^LocalDate date]
  (and (< (.getValue (.getDayOfWeek date)) 6) (not (holiday? date))))

(defn working-days
  "The number of working days from one LocalDate to another, both included."
  [^LocalDate from ^LocalDate to]
  (count (filter working-day? (take-while #(not (.isAfter ^LocalDate % to)) (iterate #(.plusDays ^LocalDate % 1) from)))))

(defn next-holiday
  "The first public holiday on or after a LocalDate."
  [^LocalDate date]
  (first (filter #(not (.isBefore ^LocalDate (:date %) date)) (mapcat holidays (iterate inc (.getYear date))))))
