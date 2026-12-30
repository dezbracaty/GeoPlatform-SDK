#pragma once

#include <string>
#include <cstdint>
#include <functional>

namespace trans {

    /**
     * @brief 数据库实例 ID
     */
    class DBInstanceID {
    public:
        DBInstanceID() : m_value(0) {
        }
        explicit DBInstanceID(std::int64_t value) : m_value(value) {
        }

        std::int64_t getValue() const {
            return m_value;
        }
        bool isValid() const {
            return m_value != 0;
        }

        static DBInstanceID generate() {
            static std::int64_t counter = 1;
            return DBInstanceID(counter++);
        }

        bool operator==(const DBInstanceID& other) const {
            return m_value == other.m_value;
        }

    private:
        std::int64_t m_value;
    };

    /**
     * @brief 类型 ID
     */
    class TypeID {
    public:
        constexpr TypeID() noexcept = default;
        explicit constexpr TypeID(std::uint32_t value) noexcept : m_value(value) {
        }

        constexpr std::uint32_t getValue() const noexcept {
            return m_value;
        }
        constexpr bool isValid() const noexcept {
            return m_value != 0;
        }

        constexpr bool operator==(const TypeID& other) const noexcept {
            return m_value == other.m_value;
        }
        constexpr bool operator!=(const TypeID& other) const noexcept {
            return !(*this == other);
        }
        constexpr bool operator<(const TypeID& other) const noexcept {
            return m_value < other.m_value;
        }

    private:
        std::uint32_t m_value{0};
    };

} // namespace trans

namespace std {
    template <>
    struct hash<trans::TypeID> {
        std::size_t operator()(const trans::TypeID& type) const noexcept {
            return std::hash<std::uint32_t>{}(type.getValue());
        }
    };
}
