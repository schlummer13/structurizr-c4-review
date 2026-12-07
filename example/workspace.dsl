workspace "Order Platform" "Structurizr workspace reviewed by archscript-action" {
    model {
        customer = person "Customer" "Orders products online"
        payments = softwareSystem "Payment Provider" "Card payments" "External"

        shop = softwareSystem "Shop" "Sells products" {
            web = container "Web Shop" "Storefront" "React"
            api = container "Order API" "Takes orders" "Kotlin" {
                properties {
                    "owner" "Team Orders"
                }
            }
            worker = container "Billing Worker" "Bills orders" "Go"
            db = container "Order Database" "Orders and customers" "PostgreSQL" "Database"
        }

        customer -> web "Browses and orders" "HTTPS"
        web -> api "Places orders" "HTTPS"
        web -> db "Reads the catalogue" "JDBC"
        api -> db "Stores orders" "JDBC"
        worker -> db "Reads orders" "JDBC"
        worker -> payments "Charges cards" "HTTP"
    }

    views {
        container shop {
            include *
            autolayout lr
        }
    }
}
