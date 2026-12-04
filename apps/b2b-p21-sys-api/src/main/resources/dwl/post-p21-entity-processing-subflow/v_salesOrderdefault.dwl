%dw 2.0
output application/xml

var order = payload.Transactions[0].DataElements[0].Order

// Accept an array, a single object, or null, and always return an array
fun toArray(v) = v match {
    case is Array -> v
    case is Null -> []
    else -> [v]
}

// Write a note's fields, skipping any that are not present
fun noteFields(n) = {
    (Topic: n.Topic) if (n.Topic != null),
    (Note: n.Note) if (n.Note != null),
    (NotepadClassId: n.NotepadClassId) if (n.NotepadClassId != null),
    (Mandatory: n.Mandatory) if (n.Mandatory != null)
}

var orderNotes = toArray(order.Notes.OrderNote)
---
Order @(
    "xmlns:xsi": "http://www.w3.org/2001/XMLSchema-instance",
    "xmlns:xsd": "http://www.w3.org/2001/XMLSchema"
): {
    CustomerId: order.CustomerId,
    CompanyId: order.CompanyId,
    LocationId: order.LocationId,
    ShipToId: order.ShipToId,
    PoNo: order.PoNo,
    ContactId: order.ContactId,
    Taker: order.Taker,
    Quote: order.Quote,
    Approved: order.Approved,

    (Notes: {
        (orderNotes map (n) -> OrderNote: noteFields(n))
    }) if (!isEmpty(orderNotes)),

    Lines: {
        (toArray(order.Lines.OrderLine) map (line) -> do {
            var lineNotes = toArray(line.Notes.OrderLineNote)
            ---
            OrderLine: {
                (Notes: {
                    (lineNotes map (n) -> OrderLineNote: noteFields(n))
                }) if (!isEmpty(lineNotes)),

                LineNo: line.LineNo,
                ItemId: line.ItemId,
                ItemDesc: line.ItemDesc,
                ExtendedDesc: line.ExtendedDesc,
                UnitQuantity: line.UnitQuantity,
                UnitOfMeasure: line.UnitOfMeasure,
                UnitPrice: line.UnitPrice,
                QtyOrdered: line.QtyOrdered,
                ExtendedPrice: line.ExtendedPrice,
                SourceLocId: line.SourceLocId
            }
        })
    }
}