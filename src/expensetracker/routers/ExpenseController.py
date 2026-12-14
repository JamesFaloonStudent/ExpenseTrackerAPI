from fastapi import APIRouter, HTTPException

from expensetracker.database.database import get_one_expense, insertNewExpense, deleteOneExpense, getAllExpenseNames, get_expense_by_name
from expensetracker.models.Expense import ExpenseInsertRecord

router = APIRouter(prefix="/expenses")

@router.post("/")
def insertExpense(expense : ExpenseInsertRecord):
    try :
        return insertNewExpense(expense)
    except Exception as e :
        raise HTTPException(status_code=500, detail=f"{e}")
    

@router.get("/names")
def getExpenseNames():
    try:
        return getAllExpenseNames()
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"{e}")


@router.get("/{item_id}")
def getExpenseById(item_id):
    try : 
        return get_one_expense(item_id)
    except Exception as e :
        raise HTTPException(status_code=500, detail=f"{e}")



@router.delete("/{item_id}")
def deleteExpenseById(item_id):
    try:
        return deleteOneExpense(item_id)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"{e}")
        


@router.get("/expensename/{item_name}")
def getExpenseByName(item_name):
    try:
        expense = get_expense_by_name(item_name)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"{e}")

    if expense is None:
        raise HTTPException(status_code=404, detail="Expense not found")
    return expense


