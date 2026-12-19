<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>NexGen Admin - Categories</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        body { font-family: 'Inter', sans-serif; }
    </style>
</head>
<body class="bg-gray-50 text-gray-900">

    <div class="flex h-screen overflow-hidden">
        
        <!-- SIDEBAR -->
        <aside class="w-64 bg-gray-900 text-gray-200 flex flex-col shadow-xl">
            <div class="h-16 flex items-center justify-center border-b border-gray-700">
                <span class="text-2xl font-bold text-white"><span class="text-blue-500">Nex</span>Gen</span>
            </div>
            <nav class="flex-1 overflow-y-auto py-4 px-3 space-y-2">
                <a href="admin.jsp" class="group flex items-center px-4 py-2.5 text-sm font-medium rounded-lg text-gray-400 hover:bg-gray-800 hover:text-white transition-colors">
                    <i class="fas fa-th-large mr-3 group-hover:text-blue-400"></i> Dashboard
                </a>
                <a href="user_management.jsp" class="group flex items-center px-4 py-2.5 text-sm font-medium rounded-lg text-gray-400 hover:bg-gray-800 hover:text-white transition-colors">
                    <i class="fas fa-users mr-3 group-hover:text-blue-400"></i> User Management
                </a>
                <a href="contracts_management.jsp" class="group flex items-center px-4 py-2.5 text-sm font-medium rounded-lg text-gray-400 hover:bg-gray-800 hover:text-white transition-colors">
                    <i class="fas fa-file-contract mr-3 group-hover:text-blue-400"></i> Contracts
                </a>
                <!-- New Active Link: Categories -->
                <a href="categories.jsp" class="group flex items-center px-4 py-2.5 text-sm font-medium rounded-lg bg-gray-800 text-white shadow-inner">
                    <i class="fas fa-tags mr-3 text-blue-500"></i> Categories
                </a>
                <a href="escrow_management.jsp" class="group flex items-center px-4 py-2.5 text-sm font-medium rounded-lg text-gray-400 hover:bg-gray-800 hover:text-white transition-colors">
                    <i class="fas fa-vault mr-3 group-hover:text-blue-400"></i> Escrow Orders
                </a>
            </nav>
        </aside>

        <div class="flex-1 flex flex-col">
            <!-- Header -->
            <header class="h-16 bg-white shadow-sm flex items-center justify-between px-6 border-b">
                <h1 class="text-xl font-semibold text-gray-800">Manage Product Categories</h1>
                <button onclick="openCategoryModal()" class="bg-blue-600 text-white px-4 py-2 rounded-lg text-sm font-bold hover:bg-blue-700 transition flex items-center shadow-lg shadow-blue-100">
                    <i class="fas fa-plus mr-2"></i> Add New Category
                </button>
            </header>

            <main class="flex-1 overflow-y-auto p-8 bg-gray-50">
                
                <div class="max-w-4xl mx-auto">
                    <!-- Categories List -->
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                        
                        <!-- Category Card Example 1 -->
                        <div class="bg-white p-6 rounded-2xl shadow-sm border border-gray-100 flex items-center justify-between group hover:border-blue-200 transition-all">
                            <div class="flex items-center">
                                <div class="w-12 h-12 bg-blue-50 text-blue-600 rounded-xl flex items-center justify-center text-xl mr-4 group-hover:bg-blue-600 group-hover:text-white transition-colors">
                                    <i class="fas fa-mobile-alt"></i>
                                </div>
                                <div>
                                    <h4 class="font-bold text-gray-900">Electronics</h4>
                                    <p class="text-xs text-gray-400">45 Products Active</p>
                                </div>
                            </div>
                            <div class="flex space-x-2">
                                <button class="p-2 text-gray-400 hover:text-blue-600"><i class="fas fa-edit"></i></button>
                                <button class="p-2 text-gray-400 hover:text-red-600"><i class="fas fa-trash-alt"></i></button>
                            </div>
                        </div>

                        <!-- Category Card Example 2 -->
                        <div class="bg-white p-6 rounded-2xl shadow-sm border border-gray-100 flex items-center justify-between group hover:border-blue-200 transition-all">
                            <div class="flex items-center">
                                <div class="w-12 h-12 bg-purple-50 text-purple-600 rounded-xl flex items-center justify-center text-xl mr-4 group-hover:bg-purple-600 group-hover:text-white transition-colors">
                                    <i class="fas fa-tshirt"></i>
                                </div>
                                <div>
                                    <h4 class="font-bold text-gray-900">Fashion</h4>
                                    <p class="text-xs text-gray-400">120 Products Active</p>
                                </div>
                            </div>
                            <div class="flex space-x-2">
                                <button class="p-2 text-gray-400 hover:text-blue-600"><i class="fas fa-edit"></i></button>
                                <button class="p-2 text-gray-400 hover:text-red-600"><i class="fas fa-trash-alt"></i></button>
                            </div>
                        </div>

                    </div>
                </div>

            </main>
        </div>
    </div>

    <!-- ADD CATEGORY MODAL -->
    <div id="categoryModal" class="hidden fixed inset-0 bg-gray-900/50 backdrop-blur-sm flex items-center justify-center z-50">
        <div class="bg-white rounded-2xl shadow-2xl w-full max-w-md p-8 transform transition-all">
            <h3 class="text-xl font-bold text-gray-900 mb-6">Add New Category</h3>
            <form action="AddCategoryServlet" method="POST">
                <div class="space-y-4">
                    <div>
                        <label class="block text-xs font-bold text-gray-500 uppercase mb-2">Category Name</label>
                        <input type="text" name="catName" placeholder="e.g. Health & Beauty" class="w-full border border-gray-200 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-blue-100 transition" required>
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-gray-500 uppercase mb-2">Icon Class (FontAwesome)</label>
                        <input type="text" name="catIcon" placeholder="e.g. fa-heart" class="w-full border border-gray-200 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-blue-100 transition" required>
                    </div>
                </div>
                <div class="flex justify-end mt-8 space-x-3">
                    <button type="button" onclick="closeCategoryModal()" class="px-6 py-2.5 text-sm font-bold text-gray-500 hover:text-gray-700">Cancel</button>
                    <button type="submit" class="px-6 py-2.5 bg-blue-600 text-white rounded-xl font-bold hover:bg-blue-700 shadow-lg shadow-blue-100 transition active:scale-95">Save Category</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function openCategoryModal() {
            document.getElementById('categoryModal').classList.remove('hidden');
        }
        function closeCategoryModal() {
            document.getElementById('categoryModal').classList.add('hidden');
        }
    </script>
</body>
</html>