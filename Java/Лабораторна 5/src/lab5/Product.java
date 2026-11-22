package lab5;

/**
 * Клас Product (Продукт) для лабораторної роботи №5.
 * Містить 4 поля відповідно до завдання:
 * - дата виробництва (productionDate)
 * - виробник (manufacturer)
 * - місто виробництва (city)
 * - термін придатності (expirationDate)
 */
public class Product {

    private String productionDate;
    private String manufacturer;
    private String city;
    private String expirationDate;

    /**
     * Конструктор з параметрами для створення нового об'єкта Product.
     *
     * @param productionDate дата виробництва
     * @param manufacturer   виробник
     * @param city           місто виробництва
     * @param expirationDate термін придатності
     */
    public Product(String productionDate, String manufacturer, String city, String expirationDate) {
        this.productionDate = productionDate;
        this.manufacturer = manufacturer;
        this.city = city;
        this.expirationDate = expirationDate;
    }

    public String getProductionDate() {
        return productionDate;
    }

    public void setProductionDate(String productionDate) {
        this.productionDate = productionDate;
    }

    public String getManufacturer() {
        return manufacturer;
    }

    public void setManufacturer(String manufacturer) {
        this.manufacturer = manufacturer;
    }

    public String getCity() {
        return city;
    }

    public void setCity(String city) {
        this.city = city;
    }

    public String getExpirationDate() {
        return expirationDate;
    }

    public void setExpirationDate(String expirationDate) {
        this.expirationDate = expirationDate;
    }

    @Override
    public String toString() {
        return String.format(
                "Продукт [Дата вир.: %s | Виробник: %s | Місто: %s | Термін придатн.: %s]",
                productionDate, manufacturer, city, expirationDate
        );
    }
}
