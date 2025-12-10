/// <reference path="../pb_data/types.d.ts" />

// Example: Log all record creations
onRecordAfterCreateSuccess((e) => {
    console.log("Record created:", e.record.collection().name, e.record.id)
})

// Example: Send welcome email on user registration
// onRecordAfterCreateSuccess((e) => {
//     if (e.record.collection().name !== "users") return
//     
//     const email = e.record.email()
//     console.log("New user registered:", email)
//     
//     // Send email using your preferred method
// }, "users")

// Example: Validate data before creation
// onRecordCreateRequest((e) => {
//     if (e.record.collection().name !== "posts") return
//     
//     const title = e.record.get("title")
//     if (title.length < 3) {
//         throw new BadRequestError("Title must be at least 3 characters")
//     }
// }, "posts")

// Example: Custom API endpoint
// routerAdd("GET", "/api/hello", (e) => {
//     return e.json(200, { message: "Hello from PocketBase!" })
// })

console.log("🪝 Hooks loaded successfully!")
