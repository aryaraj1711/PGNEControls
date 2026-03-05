import sqlite3
from datetime import datetime
import os  
  
__all__ =["fetch_cap_times_list","fetch_cap_time","check_row_exists"]
def fetch_cap_times_list(db_file,table_name):
    filename ,ext= os.path.splitext(os.path.basename(db_file))
    # table_name=prfxtable+"_hist_index"
    conn = sqlite3.connect(db_file)
    c = conn.cursor()
    c.execute("SELECT * FROM "+table_name)
    result = c.fetchall()
    conn.close()
    time_list = [row[1] for row in result]
    return time_list
def fetch_cap_time(time_list):
    date1 = datetime.strptime(time_list[0], '%Y-%m-%d %H:%M:%S')
    date2 = datetime.strptime(time_list[1], '%Y-%m-%d %H:%M:%S')
    difference = date2 - date1
    return difference
def check_row_exists(db_file, row_no,table_name):
    if row_no < 1:
        return False
    filename ,ext= os.path.splitext(os.path.basename(db_file))
    # table_name=table_name
    conn = sqlite3.connect(db_file)
    c = conn.cursor()
    c.execute("SELECT * FROM {} LIMIT 1 OFFSET {}".format(table_name, row_no - 1))
    row = c.fetchone()
    conn.close()
    return row is not None
if __name__ == '__main__':
    print(check_row_exists("DataLogger_KioNode2.db", 3))
    # if result:
    #     print("The row exists.")
    # else:
    #     print("The row does not exist.")
    # result = fetch_cap_times_list('DataLogger_KioNode2.db')
    # print(fetch_cap_time(result))