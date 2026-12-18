
package com.evfleet.backend.controller;

import com.evfleet.backend.model.Booking;
import com.evfleet.backend.model.ChargerAvailability;
import com.evfleet.backend.model.ChargingStation;
import com.evfleet.backend.security.CurrentUser;
import com.evfleet.backend.service.BookingService;
import com.evfleet.backend.service.StationService;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;

import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/stations")
public class StationController {

    private final StationService service;
    private final BookingService bookings;

    public StationController(
            StationService service,
            BookingService bookings
    ) {
        this.service = service;
        this.bookings = bookings;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)

    // Creating new station.
    public ChargingStation create(
            Authentication auth,
            @Valid @RequestBody ChargingStation body
    ) {
        return service.create(CurrentUser.subject(auth), body);
    }

    //List all the available stations.
    @GetMapping
    public List<ChargingStation> list() {
        return service.list();
    }

    //List nearby stations based on the provided latitude, longitude, and radius in kilometers.
    @GetMapping("/nearby")
    public List<ChargingStation> nearby(
            @RequestParam double latitude,
            @RequestParam double longitude,
            @RequestParam double radiusKm
    ) {
        return service.nearby(latitude, longitude, radiusKm);
    }

    //List stations owned by the authenticated user.
    @GetMapping("/mine")
    public List<ChargingStation> mine(Authentication auth) {
        return service.mine(CurrentUser.subject(auth));
    }

    //get station by id.
    @GetMapping("/{id}")
    public ChargingStation get(@PathVariable Long id) {
        return service.get(id);
    }

    //Update station details by id.
    @PutMapping("/{id}")
    public ChargingStation update(
            Authentication auth,
            @PathVariable Long id,
            @Valid @RequestBody ChargingStation body
    ) {
        return service.update(CurrentUser.subject(auth), id, body);
    }

    //Set the status (active/inactive) of a station by id.
    @PutMapping("/{id}/status")
    public ChargingStation setStatus(
            Authentication auth,
            @PathVariable Long id,
            @Valid @RequestBody StatusRequest body
    ) {
        return service.setActive(
                CurrentUser.subject(auth),
                id,
                body.active()
        );
    }

    //Delete a station by id (soft delete).
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(Authentication auth, @PathVariable Long id) {
        service.deactivate(CurrentUser.subject(auth), id);
    }

    //Get the availability of a station by id.
    @GetMapping("/{id}/availability")
    public List<ChargerAvailability> availability(
            @PathVariable Long id
    ) {
        return service.availability(id);
    }

    //Add new availability window for a station by id.
    @PostMapping("/{id}/availability")
    @ResponseStatus(HttpStatus.CREATED)
    public ChargerAvailability addAvailability(
            Authentication auth,
            @PathVariable Long id,
            @Valid @RequestBody ChargerAvailability body
    ) {
        return service.addAvailability(
                CurrentUser.subject(auth),
                id,
                body
        );
    }

    //Update an existing availability window for a station by id and windowId.
    @PutMapping("/{id}/availability/{windowId}")
    public ChargerAvailability updateAvailability(
            Authentication auth,
            @PathVariable Long id,
            @PathVariable Long windowId,
            @Valid @RequestBody ChargerAvailability body
    ) {
        return service.updateAvailability(
                CurrentUser.subject(auth),
                id,
                windowId,
                body
        );
    }

    //Delete an availability window for a station by id and windowId.
    @DeleteMapping("/{id}/availability/{windowId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteAvailability(
            Authentication auth,
            @PathVariable Long id,
            @PathVariable Long windowId
    ) {
        service.deleteAvailability(
                CurrentUser.subject(auth),
                id,
                windowId
        );
    }

    //Get all bookings for a station by id.
    @GetMapping("/{id}/bookings")
    public List<Booking> bookings(
            Authentication auth,
            @PathVariable Long id
    ) {
        return bookings.stationBookings(
                CurrentUser.subject(auth),
                id
        );
    }

    //Record class to represent the request body for setting the status of a station.
    public record StatusRequest(
            @NotNull Boolean active
    ) {}
}
