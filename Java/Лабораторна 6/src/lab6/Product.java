package lab6;

/**
 * Клас Product (Продукт) для лабораторної роботи №6.
 * Містить порядковий номер запису (id) для 2-го рівня та 4 поля з 1-го рівня:
 * - id (порядковий/унікальний номер запису у таблиці БД)
 * - productionDate (дата виробництва)
 * - manufacturer (виробник)
 * - city (місто виробництва)
 * - expirationDate (термін придатності)
 */
public class Product {

    private int id;
    private String productionDate;
    private String manufacturer;
    private String city;
    private String expirationDate;

    public Product(int id, String productionDate, String manufacturer, String city, String expirationDate) {
        this.id = id;
        this.productionDate = productionDate;
        this.manufacturer = manufacturer;
        this.city = city;
        this.expirationDate = expirationDate;
    }

    public Product(String productionDate, String manufacturer, String city, String expirationDate) {
        this(0, productionDate, manufacturer, city, expirationDate);
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getProductionDate() {
        return productionDate;
    }

    public String getManufacturer() {
        return manufacturer;
    }

    public String getCity() {
        return city;
    }

    public String getExpirationDate() {
        return expirationDate;
    }

    @Override
    public String toString() {
        return String.format(
                "| %-4d | %-16s | %-18s | %-15s | %-18s |",
                id, productionDate, manufacturer, city, expirationDate
        );
    }
}
