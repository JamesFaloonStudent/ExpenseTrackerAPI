from fastapi import APIRouter, HTTPException

from expensetracker.database.database import get_one_expense, insertNewExpense, deleteOneExpense, getAllExpenseNames, get_expense_by_name, update_expense
from expensetracker.models.Expense import ExpenseInsertRecord, ExpenseUpdateRecord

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



@router.put("/{item_id}")
def updateExpenseById(item_id : str, expense : ExpenseUpdateRecord):
    try:
        updated = update_expense(item_id, expense)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"{e}")

    if updated is None:
        raise HTTPException(status_code=404, detail="Expense not found")
    return updated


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


