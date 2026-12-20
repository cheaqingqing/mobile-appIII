<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\Property;
use Illuminate\Http\Request;

class PropertyController extends Controller
{
    // 1. Display all available properties
    public function index()
    {
        $properties = Property::where('status', 'available')
            ->latest()
            ->paginate(10);

        return response()->json([
            'message' => 'Properties retrieved successfully',
            'data' => $properties
        ], 200);
    }

    // 2. Display one property
    public function show(Property $property)
    {
        return response()->json([
            'message' => 'Property retrieved successfully',
            'data' => $property
        ], 200);
    }

    // 3. Display properties belonging to logged-in owner
    public function myProperties(Request $request)
    {
        $user = $request->user();

        if ($user->role !== 'owner') {
            return response()->json([
                'message' => 'Only owners can access this feature'
            ], 403);
        }

        $properties = Property::where('owner_id', $user->id)
            ->latest()
            ->paginate(10);

        return response()->json([
            'message' => 'Your properties retrieved successfully',
            'data' => $properties
        ], 200);
    }

    // 4. Create a new property
    public function store(Request $request)
    {
        $user = $request->user();

        if ($user->role !== 'owner') {
            return response()->json([
                'message' => 'Only owners can create properties'
            ], 403);
        }

        $validated = $request->validate([
            'title' => 'required|string|max:255',
            'type' => 'required|in:house,room',
            'description' => 'nullable|string',
            'price' => 'required|numeric|min:0',
            'currency' => 'nullable|string|max:3',
            'address' => 'required|string|max:255',
            'latitude' => 'nullable|numeric|between:-90,90',
            'longitude' => 'nullable|numeric|between:-180,180',
            'status' => 'nullable|in:available,rented',
        ]);

        $validated['owner_id'] = $user->id;
        $validated['currency'] = $validated['currency'] ?? 'KHR';
        $validated['status'] = $validated['status'] ?? 'available';

        $property = Property::create($validated);

        return response()->json([
            'message' => 'Property created successfully',
            'data' => $property
        ], 201);
    }

    // 5. Update an existing property
    public function update(Request $request, Property $property)
    {
        $user = $request->user();

        if ($user->role !== 'owner') {
            return response()->json([
                'message' => 'Only owners can update properties'
            ], 403);
        }

        // Make sure this property belongs to the logged-in owner
        if ($property->owner_id !== $user->id) {
            return response()->json([
                'message' => 'You are not authorized to update this property'
            ], 403);
        }

        $validated = $request->validate([
            'title' => 'sometimes|required|string|max:255',
            'type' => 'sometimes|required|in:house,room',
            'description' => 'nullable|string',
            'price' => 'sometimes|required|numeric|min:0',
            'currency' => 'sometimes|nullable|string|max:3',
            'address' => 'sometimes|required|string|max:255',
            'latitude' => 'nullable|numeric|between:-90,90',
            'longitude' => 'nullable|numeric|between:-180,180',
            'status' => 'sometimes|required|in:available,rented',
        ]);

        $property->update($validated);

        return response()->json([
            'message' => 'Property updated successfully',
            'data' => $property->fresh()
        ], 200);
    }

    // 6. Delete a property
    public function destroy(Request $request, Property $property)
    {
        $user = $request->user();

        if ($user->role !== 'owner') {
            return response()->json([
                'message' => 'Only owners can delete properties'
            ], 403);
        }

        // Make sure this property belongs to the logged-in owner
        if ($property->owner_id !== $user->id) {
            return response()->json([
                'message' => 'You are not authorized to delete this property'
            ], 403);
        }

        $property->delete();

        return response()->json([
            'message' => 'Property deleted successfully'
        ], 200);
    }
}
