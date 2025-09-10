<?php

namespace App\Http\Controllers\Api;

use App\Models\Quotes;
use Illuminate\Http\Request;
use App\Http\Controllers\Controller;

class QuotesController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        return response()->json(Quotes::all());
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $quotes = Quotes::create($request->all());
        return response()->json($quotes, 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
        return response()->json(Quotes::findOrFail($id));
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        $quotes = Quotes::findOrFail($id);
        $quotes->update($request->all());
        return response()->json($quotes);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        $quotes = Quotes::findOrFail($id);
        $quotes->delete();
        return response()->json(null, 204);
    }
}
